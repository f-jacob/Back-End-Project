package services

import (
	"errors"
	"konsulku/config"
	"konsulku/models"
	"konsulku/repositories"
)

type AppointmentService struct {
	Repo *repositories.AppointmentRepo
}

func NewAppointmentService() *AppointmentService {
	return &AppointmentService{
		Repo: &repositories.AppointmentRepo{},
	}
}

func (s *AppointmentService) CreateBooking(appt *models.Appointment) error {
	appt.Status = "pending"
	return s.Repo.Create(appt)
}

func (s *AppointmentService) GetAppointmentsByIDAndRole(userID uint, role string) ([]models.Appointment, error) {
	if role == "mahasiswa" {
		var mhs models.Mahasiswa
		if err := config.DB.Where("user_id = ?", userID).First(&mhs).Error; err != nil {
			return nil, err
		}
		return s.Repo.GetAllForMahasiswa(mhs.ID)
	} else if role == "dosen" {
		var dsn models.Dosen
		if err := config.DB.Where("user_id = ?", userID).First(&dsn).Error; err != nil {
			return nil, err
		}
		return s.Repo.GetAllForDosen(dsn.ID)
	}
	return nil, errors.New("invalid role")
}
