package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net/http"
	"net/url"
	"os"
)

// ================= WHATSAPP INTEGRATION =================
// Kami menggunakan Twilio WhatsApp API
// Dokumentasi: https://www.twilio.com/docs/whatsapp

// WhatsApp config (dari environment variables)
var (
	TWILIO_ACCOUNT_SID   = os.Getenv("TWILIO_ACCOUNT_SID")      // Dari Twilio Console
	TWILIO_AUTH_TOKEN    = os.Getenv("TWILIO_AUTH_TOKEN")       // Dari Twilio Console
	TWILIO_WHATSAPP_FROM = os.Getenv("TWILIO_WHATSAPP_FROM")   // +14155238886 atau nomor Twilio Anda
)

// ================= FUNGSI: SEND WHATSAPP VIA TWILIO =================

func SendWhatsAppNotification(phoneNumber string, message string) error {
	// Validasi environment variables
	if TWILIO_ACCOUNT_SID == "" || TWILIO_AUTH_TOKEN == "" {
		log.Println("WARNING: Twilio credentials not set. Set TWILIO_ACCOUNT_SID and TWILIO_AUTH_TOKEN environment variables.")
		log.Printf("Message would be sent to %s: %s\n", phoneNumber, message)
		return nil // For development, don't fail
	}

	// Format nomor: harus dengan +62 prefix
	// Input: 62811234567 → Ubah jadi +62811234567
	if phoneNumber[0:1] != "+" {
		if phoneNumber[0:2] == "62" {
			phoneNumber = "+" + phoneNumber
		} else if phoneNumber[0:1] == "0" {
			phoneNumber = "+62" + phoneNumber[1:]
		}
	}

	// Build request ke Twilio API
	urlStr := fmt.Sprintf(
		"https://api.twilio.com/2010-04-01/Accounts/%s/Messages.json",
		TWILIO_ACCOUNT_SID,
	)

	// Prepare form data
	data := url.Values{}
	data.Set("From", "whatsapp:"+TWILIO_WHATSAPP_FROM) // Format untuk WhatsApp
	data.Set("To", "whatsapp:"+phoneNumber)             // Format untuk WhatsApp
	data.Set("Body", message)

	// Send request
	req, err := http.NewRequest("POST", urlStr, bytes.NewBufferString(data.Encode()))
	if err != nil {
		return err
	}

	// Set headers
	req.SetBasicAuth(TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN)
	req.Header.Add("Content-Type", "application/x-www-form-urlencoded")

	// HTTP client
	client := &http.Client{}
	resp, err := client.Do(req)
	if err != nil {
		return err
	}
	defer resp.Body.Close()

	// Read response
	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return err
	}

	// Check status code
	if resp.StatusCode != 201 && resp.StatusCode != 200 {
		var errorResponse map[string]interface{}
		json.Unmarshal(body, &errorResponse)
		log.Printf("Twilio API error: %v", errorResponse)
		return fmt.Errorf("Twilio API error: %s", resp.Status)
	}

	// Log success
	var response map[string]interface{}
	json.Unmarshal(body, &response)
	log.Printf("WhatsApp sent successfully to %s. SID: %v", phoneNumber, response["sid"])

	return nil
}

// ================= ALTERNATIF: WHATSAPP BUSINESS API LOKAL =================
// Jika mau pakai WhatsApp Business API langsung (tanpa Twilio):

func SendWhatsAppNotificationLocal(phoneNumber string, message string) error {
	// Format: nomor tanpa +
	// Contoh: 62811234567

	// Endpoint WhatsApp Business API (biasanya di localhost:3000 atau URL service Anda)
	urlStr := os.Getenv("WHATSAPP_API_URL") // Default: http://localhost:3000/send
	if urlStr == "" {
		urlStr = "http://localhost:3000/send"
	}

	// Prepare request body
	payload := map[string]interface{}{
		"phone": phoneNumber,
		"message": message,
	}

	jsonData, _ := json.Marshal(payload)

	// Send request
	resp, err := http.Post(urlStr, "application/json", bytes.NewBuffer(jsonData))
	if err != nil {
		log.Printf("Error sending WhatsApp (local): %v", err)
		return err
	}
	defer resp.Body.Close()

	// Check status
	if resp.StatusCode != 200 {
		body, _ := io.ReadAll(resp.Body)
		return fmt.Errorf("WhatsApp API error: %s", string(body))
	}

	log.Printf("WhatsApp sent successfully to %s via local API", phoneNumber)
	return nil
}

// ================= SETUP INSTRUCTIONS =================

/*
## OPSI 1: TWILIO WHATSAPP API (RECOMMENDED)

### Step 1: Create Twilio Account
1. Go to https://www.twilio.com
2. Sign up and verify your account
3. Create new project
4. Copy Account SID and Auth Token

### Step 2: Enable WhatsApp Sandbox
1. Go to Twilio Console → Messaging → Whatsapp Sandbox
2. Scan QR code dengan WhatsApp Anda
3. Kirim pesan "join <code>" ke nomor Twilio mereka
4. Sekarang Anda bisa kirim WhatsApp melalui Twilio API

### Step 3: Set Environment Variables
# Di terminal (Windows Command Prompt):
set TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxx
set TWILIO_AUTH_TOKEN=your_auth_token_here
set TWILIO_WHATSAPP_FROM=+14155238886

# Di .env file:
TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxx
TWILIO_AUTH_TOKEN=your_auth_token_here
TWILIO_WHATSAPP_FROM=+14155238886

### Step 4: Load environment variables di main.go dan jalankan

---

## OPSI 2: WHATSAPP BUSINESS API LOKAL

Jika mau setup WhatsApp Business API sendiri (lebih kompleks):
1. Install WhatsApp API service (contoh: docker run -p 3000:3000 my-whatsapp-api)
2. Set environment variable:
   set WHATSAPP_API_URL=http://localhost:3000/send
3. Gunakan SendWhatsAppNotificationLocal() sebagai ganti SendWhatsAppNotification()

---

## OPSI 3: DISABLE WHATSAPP (FOR DEVELOPMENT)

Jika belum siap setup WhatsApp, tinggal jalankan aplikasi tanpa environment variables.
Sistem akan log message ke console dan lanjut tanpa error.

---

## Testing WhatsApp Integration

curl -X POST http://localhost:8080/api/send-notification \
  -H "Content-Type: application/json" \
  -d '{"user_id": 5}'

---

## Format Nomor WhatsApp
Input dari Flutter: 62811234567 (tanpa +)
Twilio format: +62811234567 (dengan +)
Fungsi SendWhatsAppNotification() otomatis convert

*/
