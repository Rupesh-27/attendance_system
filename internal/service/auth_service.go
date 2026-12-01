package service

import (
	"context"
	"errors"
	"time"

	"github.com/google/uuid"
	"golang.org/x/crypto/bcrypt"

	"location-attendance/internal/domain"
	"location-attendance/internal/repository"
	"location-attendance/pkg/jwt"
)

type authService struct {
	employeeRepo   repository.EmployeeRepository
	attendanceRepo repository.AttendanceRepository
	jwtSecret      string
	jwtExpiration  time.Duration
}

func NewAuthService(
	employeeRepo repository.EmployeeRepository,
	attendanceRepo repository.AttendanceRepository,
	jwtSecret string,
	jwtExpiration time.Duration,
) AuthService {
	return &authService{
		employeeRepo:   employeeRepo,
		attendanceRepo: attendanceRepo,
		jwtSecret:      jwtSecret,
		jwtExpiration:  jwtExpiration,
	}
}

func (s *authService) Login(ctx context.Context, params LoginParams) (*AuthResult, error) {
	if params.EmployeeCode == "" || params.Password == "" {
		return nil, domain.ErrInvalidCredentials
	}

	emp, err := s.employeeRepo.GetByCode(ctx, params.EmployeeCode)
	if err != nil {
		if errors.Is(err, domain.ErrEmployeeNotFound) {
			return nil, domain.ErrInvalidCredentials
		}
		return nil, err
	}

	if err := bcrypt.CompareHashAndPassword([]byte(emp.PasswordHash), []byte(params.Password)); err != nil {
		return nil, domain.ErrInvalidCredentials
	}

	if err := emp.CanAuthenticate(); err != nil {
		return nil, err
	}

	// One Device, One Login restriction is disabled:
	// When already logged in on a previous device, auto-checkout any active attendance session
	// before terminating the previous session and issuing a new token for this device.
	isDifferentOrUnknownDevice := emp.ActiveSessionID != nil &&
		(params.DeviceID == "" || emp.DeviceID == nil || *emp.DeviceID != params.DeviceID)

	if isDifferentOrUnknownDevice && s.attendanceRepo != nil {
		activeSession, attErr := s.attendanceRepo.GetActiveSession(ctx, emp.ID)
		if attErr == nil && activeSession != nil {
			now := time.Now().UTC()
			gps := domain.GPSLocation{
				Latitude:       activeSession.CheckInLatitude,
				Longitude:      activeSession.CheckInLongitude,
				AccuracyMeters: activeSession.CheckInAccuracyMeters,
				CapturedAt:     now,
				Address:        activeSession.CheckInAddress,
			}
			if endErr := activeSession.CompleteCheckoutWithReason(
				now,
				gps,
				activeSession.CheckInDistanceMeters,
				domain.CheckoutReasonAutoNewDeviceLogin,
			); endErr != nil {
				return nil, endErr
			}
			if updateErr := s.attendanceRepo.UpdateSession(ctx, activeSession); updateErr != nil {
				return nil, updateErr
			}
		} else if attErr != nil && !errors.Is(attErr, domain.ErrNoActiveSession) {
			return nil, attErr
		}
	}

	if params.DeviceID != "" {
		if emp.DeviceID == nil || *emp.DeviceID != params.DeviceID {
			_ = s.employeeRepo.UpdateDeviceBinding(ctx, emp.ID, &params.DeviceID, &params.DeviceModel)
			emp.DeviceID = &params.DeviceID
			emp.DeviceModel = &params.DeviceModel
		}
	}

	newSessionID := uuid.New()
	if err := s.employeeRepo.UpdateActiveSessionID(ctx, emp.ID, &newSessionID); err != nil {
		return nil, err
	}
	emp.ActiveSessionID = &newSessionID

	tokenStr, expiresAt, err := jwt.GenerateToken(emp, s.jwtSecret, s.jwtExpiration)
	if err != nil {
		return nil, err
	}

	return &AuthResult{
		AccessToken: tokenStr,
		ExpiresAt:   expiresAt,
		Employee:    emp,
	}, nil
}

func (s *authService) Logout(ctx context.Context, employeeID uuid.UUID) error {
	return s.employeeRepo.UpdateActiveSessionID(ctx, employeeID, nil)
}
