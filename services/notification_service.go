package services

import (
	"errors"
	"konsulku/config"
	"konsulku/models"
	"konsulku/repositories"
)

type NotificationService struct {
	Repo     *repositories.NotificationRepo
	ApptRepo *repositories.AppointmentRepo
}

func NewNotificationService() *NotificationService {
	return &NotificationService{
		Repo:     &repositories.NotificationRepo{},
		ApptRepo: &repositories.AppointmentRepo{},
	}
}

func (s *NotificationService) RejectAppointment(apptID uint, dosenUserID uint, alasan string) error {
	appt, err := s.ApptRepo.FindByID(apptID)
	if err != nil {
		return errors.New("appointment tidak ditemukan")
	}

	var dsn models.Dosen
	if err := config.DB.Where("user_id = ?", dosenUserID).First(&dsn).Error; err != nil {
		return errors.New("dosen tidak valid")
	}

	if appt.DosenID != dsn.ID {
		return errors.New("appointment ini bukan milik anda")
	}

	appt.Status = "rejected"
	appt.AlasanPenolakan = &alasan
	if err := s.ApptRepo.Save(appt); err != nil {
		return err
	}

	var mhs models.Mahasiswa
	if err := config.DB.First(&mhs, appt.MahasiswaID).Error; err != nil {
		return errors.New("mahasiswa tidak ditemukan")
	}

	notif := &models.Notifikasi{
		UserID:      mhs.UserID,
		Judul:       "Appointment Ditolak",
		Pesan:       alasan,
		Tipe:        "appointment_rejected",
		ReferensiID: appt.ID,
		IsRead:      false,
	}

	return s.Repo.Create(notif)
}

func (s *NotificationService) GetMyNotifications(userID uint) ([]models.Notifikasi, error) {
	return s.Repo.GetUnreadForUser(userID)
}
