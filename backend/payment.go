package main

import (
	"database/sql"
	"fmt"
	"log"
	"math/rand"
	"time"

	"github.com/gin-gonic/gin"
)

// ================= PAYMENT MODELS =================

type GenerateVARequest struct {
	UserID        int    `json:"user_id" binding:"required"`
	Amount        int64  `json:"amount" binding:"required"`
	PackageName   string `json:"package_name" binding:"required"`
	PaymentMethod string `json:"payment_method" binding:"required"` // bni_va or qris
	PhoneNumber   string `json:"phone_number" binding:"required"`    // 62811234567
}

type PaymentStatusResponse struct {
	UserID        int       `json:"user_id"`
	Nama          string    `json:"nama"`
	VANumber      string    `json:"va_number"`
	Amount        int64     `json:"amount"`
	PaymentStatus string    `json:"payment_status"` // unpaid, pending, paid
	PaymentMethod string    `json:"payment_method"`
	PackageName   string    `json:"package_name"`
	Deadline      time.Time `json:"deadline"`
	CreatedAt     time.Time `json:"created_at"`
}

type PendingPaymentResponse struct {
	TransactionID int       `json:"transaction_id"`
	UserID        int       `json:"user_id"`
	Nama          string    `json:"nama"`
	Email         string    `json:"email"`
	PhoneNumber   string    `json:"phone_number"`
	VANumber      string    `json:"va_number"`
	Amount        int64     `json:"amount"`
	PackageName   string    `json:"package_name"`
	PaymentStatus string    `json:"payment_status"`
	CreatedAt     time.Time `json:"created_at"`
}

type CompletePaymentRequest struct {
	UserID   int `json:"user_id" binding:"required"`
	AdminID  int `json:"admin_id" binding:"required"` // ID admin yang verify
	Notes    string `json:"notes"`
}

// ================= ENDPOINT: GENERATE VA NUMBER =================
// POST /api/generate-va
// Request: user_id, amount, package_name, payment_method, phone_number
// Response: va_number, deadline, message

func GenerateVAHandler(db *sql.DB) gin.HandlerFunc {
	return func(c *gin.Context) {
		var input GenerateVARequest

		if err := c.ShouldBindJSON(&input); err != nil {
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		// Generate VA number: 8008 + 12 random digits
		vaNumber := fmt.Sprintf("8008%012d", rand.Intn(999999999999))
		
		// Set deadline: 24 jam dari sekarang
		deadline := time.Now().Add(24 * time.Hour)

		// Update user dengan VA number dan payment status
		_, err := db.Exec(`
			UPDATE users 
			SET va_number = $1, 
			    payment_status = $2, 
			    payment_method = $3, 
			    total_payment = $4, 
			    package_name = $5,
			    phone_number = $6,
			    va_deadline = $7
			WHERE id = $8 AND id_role = 3 AND status = 'pending'
		`,
			vaNumber,
			"pending",
			input.PaymentMethod,
			input.Amount,
			input.PackageName,
			input.PhoneNumber,
			deadline,
			input.UserID,
		)

		if err != nil {
			log.Printf("Generate VA error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal generate VA number"})
			return
		}

		// Create payment transaction record
		_, err = db.Exec(`
			INSERT INTO payment_transactions 
			(user_id, va_number, amount, payment_method, payment_status, package_name)
			VALUES ($1, $2, $3, $4, $5, $6)
		`,
			input.UserID,
			vaNumber,
			input.Amount,
			input.PaymentMethod,
			"pending",
			input.PackageName,
		)

		if err != nil {
			log.Printf("Create transaction record error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal membuat record transaksi"})
			return
		}

		c.JSON(200, gin.H{
			"message": "VA number berhasil dibuat",
			"va_number": vaNumber,
			"amount": input.Amount,
			"deadline": deadline.Format("2006-01-02 15:04:05"),
			"payment_method": input.PaymentMethod,
		})
	}
}

// ================= ENDPOINT: CHECK PAYMENT STATUS =================
// GET /api/payment-status/:user_id
// Response: payment status, VA number, amount, deadline

func PaymentStatusHandler(db *sql.DB) gin.HandlerFunc {
	return func(c *gin.Context) {
		userID := c.Param("user_id")

		var response PaymentStatusResponse
		var deadline sql.NullTime

		err := db.QueryRow(`
			SELECT id, nama, COALESCE(va_number, ''), total_payment, 
			       payment_status, payment_method, package_name, va_deadline, created_at
			FROM users 
			WHERE id = $1 AND id_role = 3
		`, userID).Scan(
			&response.UserID,
			&response.Nama,
			&response.VANumber,
			&response.Amount,
			&response.PaymentStatus,
			&response.PaymentMethod,
			&response.PackageName,
			&deadline,
			&response.CreatedAt,
		)

		if err == sql.ErrNoRows {
			c.JSON(404, gin.H{"error": "User tidak ditemukan"})
			return
		}

		if err != nil {
			log.Printf("Payment status error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal ambil data pembayaran"})
			return
		}

		if deadline.Valid {
			response.Deadline = deadline.Time
		}

		c.JSON(200, response)
	}
}

// ================= ENDPOINT: GET PENDING PAYMENTS (ADMIN) =================
// GET /api/pending-payments
// Response: list of pending payments untuk admin

func PendingPaymentsHandler(db *sql.DB) gin.HandlerFunc {
	return func(c *gin.Context) {
		rows, err := db.Query(`
			SELECT pt.id, u.id, u.nama, u.email, u.phone_number,
			       pt.va_number, pt.amount, pt.package_name, pt.payment_status, pt.transaction_date
			FROM payment_transactions pt
			JOIN users u ON pt.user_id = u.id
			WHERE pt.payment_status = 'pending'
			ORDER BY pt.transaction_date DESC
		`)

		if err != nil {
			log.Printf("Pending payments error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal ambil data pembayaran pending"})
			return
		}
		defer rows.Close()

		payments := make([]PendingPaymentResponse, 0) // Initialize as empty slice

		for rows.Next() {
			var payment PendingPaymentResponse
			err := rows.Scan(
				&payment.TransactionID,
				&payment.UserID,
				&payment.Nama,
				&payment.Email,
				&payment.PhoneNumber,
				&payment.VANumber,
				&payment.Amount,
				&payment.PackageName,
				&payment.PaymentStatus,
				&payment.CreatedAt,
			)

			if err != nil {
				log.Printf("Scan pending payment error: %v", err)
				continue
			}

			payments = append(payments, payment)
		}

		c.JSON(200, payments)
	}
}

// ================= ENDPOINT: COMPLETE PAYMENT (ADMIN VERIFY) =================
// PUT /api/complete-payment/:user_id
// Admin verify pembayaran → set status = active + payment_status = paid

func CompletePaymentHandler(db *sql.DB) gin.HandlerFunc {
	return func(c *gin.Context) {
		userID := c.Param("user_id")

		var input struct {
			AdminID int    `json:"admin_id" binding:"required"`
			Notes   string `json:"notes"`
		}

		if err := c.ShouldBindJSON(&input); err != nil {
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		// Get user info untuk notifikasi
		var user struct {
			Nama        string
			Email       string
			PhoneNumber string
			PackageName string
			Total       int64
		}

		err := db.QueryRow(
			`SELECT nama, email, phone_number, package_name, total_payment 
			 FROM users WHERE id = $1`,
			userID,
		).Scan(&user.Nama, &user.Email, &user.PhoneNumber, &user.PackageName, &user.Total)

		if err != nil {
			c.JSON(404, gin.H{"error": "User tidak ditemukan"})
			return
		}

		// Start transaction
		tx, err := db.Begin()
		if err != nil {
			c.JSON(500, gin.H{"error": "Gagal memulai transaksi"})
			return
		}
		defer tx.Rollback()

		// Update user: status = active, payment_status = paid
		_, err = tx.Exec(`
			UPDATE users 
			SET status = 'active', 
			    payment_status = 'paid',
			    verified_at = CURRENT_TIMESTAMP
			WHERE id = $1
		`, userID)

		if err != nil {
			log.Printf("Update user status error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal update status user"})
			return
		}

		// Update payment_transactions: payment_status = success
		_, err = tx.Exec(`
			UPDATE payment_transactions 
			SET payment_status = 'success', 
			    verified_at = CURRENT_TIMESTAMP,
			    verified_by = $1,
			    notes = $2
			WHERE user_id = $3 AND payment_status = 'pending'
		`, input.AdminID, input.Notes, userID)

		if err != nil {
			log.Printf("Update transaction error: %v", err)
			c.JSON(500, gin.H{"error": "Gagal update transaksi"})
			return
		}

		// Create notification record
		message := fmt.Sprintf(
			"Halo %s, pembayaran Anda untuk %s sebesar Rp %d telah dikonfirmasi! Akun Anda sudah aktif. Silakan login dengan email %s. Selamat belajar di Bimbel Bintang Muda Center!",
			user.Nama,
			user.PackageName,
			user.Total,
			user.Email,
		)

		_, err = tx.Exec(`
			INSERT INTO notifications 
			(user_id, type, message, sent_via, phone_number)
			VALUES ($1, $2, $3, $4, $5)
		`,
			userID,
			"payment_success",
			message,
			"whatsapp",
			user.PhoneNumber,
		)

		if err != nil {
			log.Printf("Create notification record error: %v", err)
			// Don't fail, just log it
		}

		err = tx.Commit()
		if err != nil {
			c.JSON(500, gin.H{"error": "Gagal commit transaksi"})
			return
		}

		// Send WhatsApp notification (async)
		go func() {
			err := SendWhatsAppNotification(user.PhoneNumber, message)
			if err != nil {
				log.Printf("Send WhatsApp error: %v", err)
				// Update notification record: is_sent = false
				db.Exec(
					`UPDATE notifications SET is_sent = false WHERE user_id = $1 AND type = 'payment_success' LIMIT 1`,
					userID,
				)
			} else {
				// Update notification record: is_sent = true, sent_at = now
				db.Exec(
					`UPDATE notifications SET is_sent = true, sent_at = CURRENT_TIMESTAMP WHERE user_id = $1 AND type = 'payment_success' AND is_sent = false LIMIT 1`,
					userID,
				)
			}
		}()

		c.JSON(200, gin.H{
			"message": "Pembayaran berhasil dikonfirmasi dan notifikasi WhatsApp akan dikirim",
			"user_id": userID,
			"status": "active",
			"payment_status": "paid",
		})
	}
}

// ================= ENDPOINT: SEND MANUAL NOTIFICATION =================
// POST /api/send-notification
// Untuk manual resend notifikasi kalau ada yang gagal

func SendNotificationHandler(db *sql.DB) gin.HandlerFunc {
	return func(c *gin.Context) {
		var input struct {
			UserID int `json:"user_id" binding:"required"`
		}

		if err := c.ShouldBindJSON(&input); err != nil {
			c.JSON(400, gin.H{"error": err.Error()})
			return
		}

		// Get unsent notification
		var notification struct {
			ID          int
			PhoneNumber string
			Message     string
		}

		err := db.QueryRow(`
			SELECT id, phone_number, message 
			FROM notifications 
			WHERE user_id = $1 AND is_sent = false AND sent_via = 'whatsapp'
			LIMIT 1
		`, input.UserID).Scan(
			&notification.ID,
			&notification.PhoneNumber,
			&notification.Message,
		)

		if err == sql.ErrNoRows {
			c.JSON(404, gin.H{"error": "Tidak ada notifikasi yang pending"})
			return
		}

		if err != nil {
			c.JSON(500, gin.H{"error": "Gagal ambil notifikasi"})
			return
		}

		// Send WhatsApp
		err = SendWhatsAppNotification(notification.PhoneNumber, notification.Message)
		if err != nil {
			log.Printf("Send WhatsApp error: %v", err)
			c.JSON(500, gin.H{"error": fmt.Sprintf("Gagal kirim ke WhatsApp: %v", err)})
			return
		}

		// Update as sent
		_, err = db.Exec(`
			UPDATE notifications 
			SET is_sent = true, sent_at = CURRENT_TIMESTAMP 
			WHERE id = $1
		`, notification.ID)

		if err != nil {
			log.Printf("Update notification error: %v", err)
		}

		c.JSON(200, gin.H{
			"message": "Notifikasi berhasil dikirim ke WhatsApp",
			"phone_number": notification.PhoneNumber,
		})
	}
}
