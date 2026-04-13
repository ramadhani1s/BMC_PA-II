package main

import (
	"bmc_backend/config"
	"database/sql"
	"fmt"
	"log"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
)

func main() {
	// Load .env file
	err := godotenv.Load()
	if err != nil {
		log.Println("⚠️ .env file not found, using system environment variables")
	} else {
		log.Println("✅ .env file loaded successfully")
	}

	r := gin.Default()
	db := config.ConnectDB()

	// ================= REGISTER (Siswa - LENGKAP DENGAN DATA AYAH & IBU) =================
	r.POST("/api/register", func(c *gin.Context) {
		var input struct {
			// Data siswa
			Nama             string `json:"nama" binding:"required"`
			Email            string `json:"email" binding:"required,email"`
			Password         string `json:"password" binding:"required"`
			PhoneNumber      string `json:"phone_number" binding:"required"`
			Kelas            string `json:"kelas" binding:"required"`
			AsalSekolah      string `json:"asal_sekolah" binding:"required"`
			AlamatSiswa      string `json:"alamat_siswa" binding:"required"`
			FotoTandaTangan  string `json:"foto_tanda_tangan"`
			PersetujuanLogin bool   `json:"persetujuan_login"`
			TandaTanganOTP   string `json:"tanda_tangan_otp"`

			// Data Ayah
			NamaAyah      string `json:"nama_ayah" binding:"required"`
			PekerjaanAyah string `json:"pekerjaan_ayah"`
			PhoneAyah     string `json:"phone_ayah" binding:"required"`
			AlamatAyah    string `json:"alamat_ayah"`

			// Data Ibu
			NamaIbu      string `json:"nama_ibu" binding:"required"`
			PekerjaanIbu string `json:"pekerjaan_ibu"`
			PhoneIbu     string `json:"phone_ibu" binding:"required"`
			AlamatIbu    string `json:"alamat_ibu"`
		}

		if err := c.ShouldBindJSON(&input); err != nil {
			log.Printf("❌ JSON Bind Error: %v", err)
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		log.Printf("✅ REGISTER SISWA BARU:")
		log.Printf("   Nama: %s | Email: %s | Phone: %s", input.Nama, input.Email, input.PhoneNumber)
		log.Printf("   Kelas: %s | Sekolah: %s", input.Kelas, input.AsalSekolah)
		log.Printf("   Ayah: %s | Ibu: %s", input.NamaAyah, input.NamaIbu)

		// 1. INSERT ke users table (status = pending, menunggu verifikasi admin)
		var userId int
		err := db.QueryRow(
			`INSERT INTO users (id_role, nama, email, password, phone_number, status, registration_verified) 
			 VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING id`,
			3, // 3 = siswa
			input.Nama,
			input.Email,
			input.Password,
			input.PhoneNumber,
			"pending", // PENDING - menunggu verifikasi admin
			false,
		).Scan(&userId)

		if err != nil {
			log.Printf("❌ Users Insert Error: %v", err)
			c.JSON(500, gin.H{"error": fmt.Sprintf("Email mungkin sudah digunakan: %v", err)})
			return
		}

		log.Printf("✅ Users inserted (ID: %d)", userId)

		// 2. INSERT ke siswa table
		_, err = db.Exec(
			`INSERT INTO siswa (user_id, kelas, asal_sekolah, alamat_lengkap, foto_tanda_tangan, persetujuan_login, tanda_tangan_orang_tua) 
			 VALUES ($1, $2, $3, $4, $5, $6, $7)`,
			userId,
			input.Kelas,
			input.AsalSekolah,
			input.AlamatSiswa,
			input.FotoTandaTangan,
			input.PersetujuanLogin,
			input.TandaTanganOTP,
		)

		if err != nil {
			log.Printf("❌ Siswa Insert Error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal menyimpan data siswa"})
			return
		}

		log.Printf("✅ Siswa data inserted")

		// 3. INSERT Ayah ke orang_tua table
		_, err = db.Exec(
			`INSERT INTO orang_tua (user_id, hubungan, nama_lengkap, pekerjaan, phone_number, alamat_lengkap) 
			 VALUES ($1, $2, $3, $4, $5, $6)`,
			userId,
			"ayah",
			input.NamaAyah,
			input.PekerjaanAyah,
			input.PhoneAyah,
			input.AlamatAyah,
		)

		if err != nil {
			log.Printf("❌ Ayah Insert Error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal menyimpan data ayah"})
			return
		}

		log.Printf("✅ Data Ayah inserted")

		// 4. INSERT Ibu ke orang_tua table
		_, err = db.Exec(
			`INSERT INTO orang_tua (user_id, hubungan, nama_lengkap, pekerjaan, phone_number, alamat_lengkap) 
			 VALUES ($1, $2, $3, $4, $5, $6)`,
			userId,
			"ibu",
			input.NamaIbu,
			input.PekerjaanIbu,
			input.PhoneIbu,
			input.AlamatIbu,
		)

		if err != nil {
			log.Printf("❌ Ibu Insert Error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal menyimpan data ibu"})
			return
		}

		log.Printf("✅ Data Ibu inserted")

		c.JSON(200, gin.H{
			"success": true,
			"message": "Register berhasil! Akun menunggu verifikasi admin. Silakan tunggu atau hubungi pihak BMC.",
			"user_id": userId,
		})
	})

	// ================= ADD MENTOR (KHUSUS ADMIN) =================
	r.POST("/api/mentors", func(c *gin.Context) {
		var input struct {
			Nama     string `json:"nama" binding:"required"`
			Email    string `json:"email" binding:"required,email"`
			Password string `json:"password" binding:"required"`
			Subject  string `json:"subject" binding:"required"`
		}

		if err := c.ShouldBindJSON(&input); err != nil {
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		_, err := db.Exec(
			`INSERT INTO users (id_role, nama, email, password, status, subject) 
			 VALUES ($1, $2, $3, $4, $5, $6)`,
			2, // 2 = mentor
			input.Nama,
			input.Email,
			input.Password,
			"active", // langsung active
			input.Subject,
		)

		if err != nil {
			log.Printf("Add mentor error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal menambahkan mentor. Email mungkin sudah digunakan."})
			return
		}

		c.JSON(200, gin.H{"message": "Mentor berhasil ditambahkan dan langsung aktif"})
	})

	// ================= LOGIN =================
	r.POST("/api/login", func(c *gin.Context) {
		var input struct {
			Email    string `json:"email" binding:"required,email"`
			Password string `json:"password" binding:"required"`
		}

		if err := c.ShouldBindJSON(&input); err != nil {
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		var user struct {
			Id     int
			Nama   string
			Email  string
			Pass   string
			Role   string
			Status string
			IdRole int
			Phone  string
		}

		err := db.QueryRow(`
			SELECT u.id, u.nama, u.email, u.password, r.name, u.status, u.id_role, COALESCE(u.phone_number, '')
			FROM users u 
			JOIN roles r ON u.id_role = r.id 
			WHERE u.email = $1`,
			input.Email,
		).Scan(&user.Id, &user.Nama, &user.Email, &user.Pass, &user.Role, &user.Status, &user.IdRole, &user.Phone)

		if err != nil {
			if err == sql.ErrNoRows {
				c.JSON(401, gin.H{"error": "Email tidak ditemukan"})
			} else {
				c.JSON(500, gin.H{"error": "Terjadi kesalahan server"})
			}
			return
		}

		if user.Pass != input.Password {
			c.JSON(401, gin.H{"error": "Password salah"})
			return
		}

		// Block login untuk admin dan mentor jika pending/rejected
		if user.Role != "siswa" {
			if user.Status == "pending" {
				c.JSON(403, gin.H{"error": "Akun belum diverifikasi admin"})
				return
			}

			if user.Status == "rejected" {
				c.JSON(403, gin.H{"error": "Akun telah ditolak"})
				return
			}
		}

		// Untuk siswa: boleh login tapi akan di-check status di frontend
		c.JSON(200, gin.H{
			"success":      true,
			"message":      "Login berhasil",
			"nama":         user.Nama,
			"role":         user.Role,
			"status":       user.Status,
			"id":           user.Id,
			"phone_number": user.Phone,
		})
	})

	// ================= GET USERS PENDING =================
	r.GET("/api/users/pending", func(c *gin.Context) {
		rows, err := db.Query(`
			SELECT id, nama, email 
			FROM users 
			WHERE status = 'pending'
		`)
		if err != nil {
			c.JSON(500, gin.H{"error": err.Error()})
			return
		}
		defer rows.Close()

		var users []gin.H
		for rows.Next() {
			var id int
			var nama, email string
			rows.Scan(&id, &nama, &email)
			users = append(users, gin.H{
				"id":    id,
				"nama":  nama,
				"email": email,
			})
		}

		c.JSON(200, users)
	})

	// ================= APPROVE USER =================
	r.PUT("/api/users/approve/:id", func(c *gin.Context) {
		id := c.Param("id")
		_, err := db.Exec("UPDATE users SET status = 'active' WHERE id = $1", id)
		if err != nil {
			c.JSON(500, gin.H{"error": err.Error()})
			return
		}
		c.JSON(200, gin.H{"message": "User berhasil di-approve"})
	})

	// ================= REJECT USER =================
	r.PUT("/api/users/reject/:id", func(c *gin.Context) {
		id := c.Param("id")
		_, err := db.Exec("UPDATE users SET status = 'rejected' WHERE id = $1", id)
		if err != nil {
			c.JSON(500, gin.H{"error": err.Error()})
			return
		}
		c.JSON(200, gin.H{"message": "User ditolak"})
	})

	// ================= GET FULL PENDING REGISTRATIONS (untuk Admin Dashboard) =================
	r.GET("/api/pending-registrations", func(c *gin.Context) {
		query := `
			SELECT 
				u.id,
				u.nama,
				u.email,
				u.phone_number,
				u.status,
				u.registration_verified,
				s.kelas,
				s.asal_sekolah,
				s.alamat_lengkap,
				COALESCE(
					(SELECT nama_lengkap FROM orang_tua WHERE user_id = u.id AND hubungan = 'ayah'),
					''
				) as nama_ayah,
				COALESCE(
					(SELECT pekerjaan FROM orang_tua WHERE user_id = u.id AND hubungan = 'ayah'),
					''
				) as pekerjaan_ayah,
				COALESCE(
					(SELECT phone_number FROM orang_tua WHERE user_id = u.id AND hubungan = 'ayah'),
					''
				) as phone_ayah,
				COALESCE(
					(SELECT alamat_lengkap FROM orang_tua WHERE user_id = u.id AND hubungan = 'ayah'),
					''
				) as alamat_ayah,
				COALESCE(
					(SELECT nama_lengkap FROM orang_tua WHERE user_id = u.id AND hubungan = 'ibu'),
					''
				) as nama_ibu,
				COALESCE(
					(SELECT pekerjaan FROM orang_tua WHERE user_id = u.id AND hubungan = 'ibu'),
					''
				) as pekerjaan_ibu,
				COALESCE(
					(SELECT phone_number FROM orang_tua WHERE user_id = u.id AND hubungan = 'ibu'),
					''
				) as phone_ibu,
				COALESCE(
					(SELECT alamat_lengkap FROM orang_tua WHERE user_id = u.id AND hubungan = 'ibu'),
					''
				) as alamat_ibu
			FROM users u
			LEFT JOIN siswa s ON u.id = s.user_id
			WHERE u.id_role = 3
			ORDER BY u.created_at DESC
		`

		rows, err := db.Query(query)
		if err != nil {
			log.Printf("❌ Query error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal memuat data"})
			return
		}
		defer rows.Close()

		var registrations []gin.H
		for rows.Next() {
			var (
				id, nama, email, phoneNumber                   string
				status                                         string
				registrationVerified                           bool
				kelas, sekolah, alamatSiswa                    string
				namaAyah, pekerjaanAyah, phoneAyah, alamatAyah string
				namaIbu, pekerjaanIbu, phoneIbu, alamatIbu     string
			)

			if err := rows.Scan(
				&id, &nama, &email, &phoneNumber, &status, &registrationVerified, &kelas, &sekolah, &alamatSiswa,
				&namaAyah, &pekerjaanAyah, &phoneAyah, &alamatAyah,
				&namaIbu, &pekerjaanIbu, &phoneIbu, &alamatIbu,
			); err != nil {
				log.Printf("❌ Scan error: %v", err)
				continue
			}

			registrations = append(registrations, gin.H{
				"id":                    id,
				"nama":                  nama,
				"email":                 email,
				"phone_number":          phoneNumber,
				"status":                status,
				"registration_verified": registrationVerified,
				"kelas":                 kelas,
				"asal_sekolah":          sekolah,
				"alamat_siswa":          alamatSiswa,
				"nama_ayah":             namaAyah,
				"pekerjaan_ayah":        pekerjaanAyah,
				"phone_ayah":            phoneAyah,
				"alamat_ayah":           alamatAyah,
				"nama_ibu":              namaIbu,
				"pekerjaan_ibu":         pekerjaanIbu,
				"phone_ibu":             phoneIbu,
				"alamat_ibu":            alamatIbu,
			})
		}

		log.Printf("✅ Found %d pending registrations", len(registrations))
		c.JSON(200, registrations)
	})

	// ================= APPROVE REGISTRATION (Update siswa status & setup verifikasi) =================
	r.PUT("/api/approve-registration/:id", func(c *gin.Context) {
		userID := c.Param("id")
		log.Printf("🔍 Approving registration for user ID: %s", userID)

		// Update users: status = 'active', registration_verified = true
		_, err := db.Exec(
			`UPDATE users 
			 SET status = 'active', registration_verified = true, verified_at = CURRENT_TIMESTAMP 
			 WHERE id = $1`,
			userID,
		)

		if err != nil {
			log.Printf("❌ Error approving: %v", err)
			c.JSON(500, gin.H{"error": "Gagal menyetujui pendaftaran"})
			return
		}

		log.Printf("✅ Registration approved for user %s", userID)
		c.JSON(200, gin.H{
			"success": true,
			"message": "Pendaftaran berhasil diverifikasi! Siswa dapat melanjutkan ke pemilihan paket.",
		})
	})

	// ================= REJECT REGISTRATION (Update siswa status to rejected) =================
	r.PUT("/api/reject-registration/:id", func(c *gin.Context) {
		userID := c.Param("id")
		log.Printf("🔍 Rejecting registration for user ID: %s", userID)

		// Update users: status = 'rejected'
		_, err := db.Exec(
			`UPDATE users 
			 SET status = 'rejected', verified_at = CURRENT_TIMESTAMP 
			 WHERE id = $1`,
			userID,
		)

		if err != nil {
			log.Printf("❌ Error rejecting: %v", err)
			c.JSON(500, gin.H{"error": "Gagal menolak pendaftaran"})
			return
		}

		log.Printf("✅ Registration rejected for user %s", userID)
		c.JSON(200, gin.H{
			"success": true,
			"message": "Pendaftaran telah ditolak.",
		})
	})

	// ================= CHECK USER STATUS =================
	r.POST("/api/check-status", func(c *gin.Context) {
		var input struct {
			Email string `json:"email" binding:"required,email"`
		}

		if err := c.ShouldBindJSON(&input); err != nil {
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		var status string
		err := db.QueryRow("SELECT status FROM users WHERE email = $1", input.Email).Scan(&status)
		if err != nil {
			if err == sql.ErrNoRows {
				c.JSON(404, gin.H{"error": "User tidak ditemukan"})
			} else {
				c.JSON(500, gin.H{"error": err.Error()})
			}
			return
		}

		c.JSON(200, gin.H{"status": status})
	})

	// ================= ADMIN DASHBOARD ENDPOINTS =================

	// GET Dashboard Statistics
	r.GET("/api/admin/dashboard/stats", func(c *gin.Context) {
		// Total siswa aktif
		var activeSiswa int
		db.QueryRow(`
			SELECT COUNT(*) FROM users 
			WHERE id_role = 3 AND status = 'active'
		`).Scan(&activeSiswa)

		// Total mentor
		var totalMentor int
		db.QueryRow(`
			SELECT COUNT(*) FROM users 
			WHERE id_role = 2 AND status = 'active'
		`).Scan(&totalMentor)

		// Total pembayaran pending
		var pendingPayments int
		db.QueryRow(`
			SELECT COUNT(*) FROM payment_transactions 
			WHERE payment_status = 'pending'
		`).Scan(&pendingPayments)

		// Total jadwal (dari tabel jadwal kalau ada)
		var totalSchedules int = 0 // Default 0 kalau struktur belum ada
		db.QueryRow(`
			SELECT COUNT(*) FROM jadwal 
		`).Scan(&totalSchedules)

		c.JSON(200, gin.H{
			"siswa_aktif":        activeSiswa,
			"mentor_total":       totalMentor,
			"pembayaran_pending": pendingPayments,
			"jadwal_total":       totalSchedules,
			"timestamp":          time.Now(),
		})
	})

	// ================= PAYMENT ENDPOINTS =================

	// 1. Generate VA Number
	r.POST("/api/generate-va", GenerateVAHandler(db))

	// 2. Check Payment Status
	r.GET("/api/payment-status/:user_id", PaymentStatusHandler(db))

	// 3. Get Pending Payments (untuk Admin)
	r.GET("/api/pending-payments", PendingPaymentsHandler(db))

	// 4. Complete Payment (Admin verify dan set user active)
	r.PUT("/api/complete-payment/:user_id", CompletePaymentHandler(db))

	// 5. Send Manual Notification (kalau ada yang gagal)
	r.POST("/api/send-notification", SendNotificationHandler(db))

	log.Println("🚀 Server berjalan di port :8080")
	log.Println("📦 Payment endpoints aktif")
	log.Println("💬 WhatsApp integration: " + getWhatsAppStatus())
	r.Run(":8080")
}

func getWhatsAppStatus() string {
	fontneToken, twilioSID, _, _ := getWhatsAppConfig()

	if fontneToken != "" {
		return "✅ WhatsApp integration: ACTIVE - Fontte API ready"
	}
	if twilioSID != "" {
		return "✅ WhatsApp integration: ACTIVE - Twilio API ready"
	}
	return "⚠️ WhatsApp integration: TEST MODE - Notifikasi belum terkirim (setup FONNTE_API_TOKEN di .env)"
}
