package services

import (
	"errors"
	"konsulku/config"
	"konsulku/models"
	"konsulku/repositories"
)

type ChatService struct {
	Repo *repositories.ChatRepo
}

func NewChatService() *ChatService {
	return &ChatService{
		Repo: &repositories.ChatRepo{},
	}
}

func (s *ChatService) SendMessage(pengirimID uint, role string, targetUserID uint, teks string) error {
	var mhsID, dosenID uint

	if role == "mahasiswa" {
		var mhs models.Mahasiswa
		if err := config.DB.Where("user_id = ?", pengirimID).First(&mhs).Error; err != nil {
			return errors.New("pengirim mahasiswa tidak ditemukan")
		}
		var dsn models.Dosen
		if err := config.DB.Where("user_id = ?", targetUserID).First(&dsn).Error; err != nil {
			return errors.New("target dosen tidak ditemukan")
		}
		mhsID = mhs.ID
		dosenID = dsn.ID
	} else if role == "dosen" {
		var dsn models.Dosen
		if err := config.DB.Where("user_id = ?", pengirimID).First(&dsn).Error; err != nil {
			return errors.New("pengirim dosen tidak ditemukan")
		}
		var mhs models.Mahasiswa
		if err := config.DB.Where("user_id = ?", targetUserID).First(&mhs).Error; err != nil {
			return errors.New("target mahasiswa tidak ditemukan")
		}
		mhsID = mhs.ID
		dosenID = dsn.ID
	} else {
		return errors.New("role tidak valid")
	}

	chat, err := s.Repo.FindChatByParticipants(mhsID, dosenID)
	if err != nil {
		chat = &models.KonsultasiChat{
			MahasiswaID: mhsID,
			DosenID:     dosenID,
		}
		if createErr := s.Repo.CreateChat(chat); createErr != nil {
			return createErr
		}
	}

	pesan := &models.Pesan{
		ChatID:     chat.ID,
		PengirimID: pengirimID,
		Teks:       teks,
	}

	return s.Repo.SaveMessage(pesan)
}

func (s *ChatService) GetMessages(pengirimID uint, role string, targetUserID uint) ([]models.Pesan, error) {
	var mhsID, dosenID uint

	if role == "mahasiswa" {
		var mhs models.Mahasiswa
		config.DB.Where("user_id = ?", pengirimID).First(&mhs)
		var dsn models.Dosen
		config.DB.Where("user_id = ?", targetUserID).First(&dsn)
		mhsID = mhs.ID
		dosenID = dsn.ID
	} else {
		var dsn models.Dosen
		config.DB.Where("user_id = ?", pengirimID).First(&dsn)
		var mhs models.Mahasiswa
		config.DB.Where("user_id = ?", targetUserID).First(&mhs)
		mhsID = mhs.ID
		dosenID = dsn.ID
	}

	chat, err := s.Repo.FindChatByParticipants(mhsID, dosenID)
	if err != nil {
		return []models.Pesan{}, nil // no chat yet
	}

	return s.Repo.GetMessagesByChatID(chat.ID)
}
