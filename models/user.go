package models

type User struct {
	ID        uint   `gorm:"primaryKey" json:"id"`
	Username  string `gorm:"unique" json:"username"`
	Password  string `json:"-"`
	Role      string `json:"role"`
	Email     string `json:"email"`
	IsActive  bool   `json:"is_active"`
}

type Dosen struct {
	ID            uint   `gorm:"primaryKey" json:"id"`
	UserID        uint   `json:"user_id"`
	User          User   `gorm:"foreignKey:UserID" json:"user"`
	Nip           string `json:"nip"`
	NamaLengkap   string `json:"nama_lengkap"`
	GelarBelakang string `json:"gelar_belakang"`
	Jabatan       string `json:"jabatan"`
	IsAvailable   bool   `json:"is_available"`
}

type Mahasiswa struct {
	ID          uint   `gorm:"primaryKey" json:"id"`
	UserID      uint   `json:"user_id"`
	User        User   `gorm:"foreignKey:UserID" json:"user"`
	Nim         string `json:"nim"`
	NamaLengkap string `json:"nama_lengkap"`
	Semester    int    `json:"semester"`
	Angkatan    int    `json:"angkatan"`
}
