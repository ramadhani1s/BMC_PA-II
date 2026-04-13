package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"
	"strings"
)

// ================= WHATSAPP INTEGRATION =================
// Kami menggunakan Fonnte API (populer di Indonesia)
// Dokumentasi: https://fonnte.com/api/documentation

// Get WhatsApp config from environment (at runtime, not init time)
func getWhatsAppConfig() (string, string, string, string) {
	fontneToken := os.Getenv("FONNTE_API_TOKEN")
	twilioSID := os.Getenv("TWILIO_ACCOUNT_SID")
	twilioToken := os.Getenv("TWILIO_AUTH_TOKEN")
	twilioFrom := os.Getenv("TWILIO_WHATSAPP_FROM")
	return fontneToken, twilioSID, twilioToken, twilioFrom
}

// ================= FUNGSI: SEND WHATSAPP VIA FONNTE =================

func SendWhatsAppNotification(phoneNumber string, message string) error {
	log.Println("═══════════════════════════════════════════")
	log.Printf("📲 KIRIM WhatsApp NOTIFICATION")
	log.Printf("   Nomor: %s", phoneNumber)
	log.Printf("   Pesan: %s", message)
	log.Println("═══════════════════════════════════════════")

	// Get config at runtime (after .env loaded)
	fontneToken, twilioSID, twilioToken, _ := getWhatsAppConfig()

	// Jika Fonnte token ada, gunakan Fonnte
	if fontneToken != "" {
		return SendWhatsAppViaFonnte(phoneNumber, message)
	}

	// Fallback: jika Twilio credentials ada
	if twilioSID != "" && twilioToken != "" {
		return SendWhatsAppViaTwilio(phoneNumber, message)
	}

	// Test mode: hanya log, tidak benar-benar kirim
	log.Println("⚠️ TEST MODE: WhatsApp credentials not set")
	log.Println("✅ Pesan AKAN dikirim namun saat ini dalam TEST MODE")
	log.Println("📝 Setup FONNTE_API_TOKEN di file .env untuk kirim WhatsApp benar-benar")
	return nil
}

// ================= FONNTE METHOD (RECOMMENDED) =================

func SendWhatsAppViaFonnte(phoneNumber string, message string) error {
	// Get Fonnte token at runtime
	fontneToken, _, _, _ := getWhatsAppConfig()

	// Format nomor untuk Fonnte: 62811234567 (tanpa +)
	phoneNumber = strings.TrimPrefix(phoneNumber, "+")
	if strings.HasPrefix(phoneNumber, "0") {
		phoneNumber = "62" + phoneNumber[1:]
	} else if !strings.HasPrefix(phoneNumber, "62") {
		phoneNumber = "62" + phoneNumber
	}

	log.Printf("📲 Fonnte: Format nomor → %s", phoneNumber)

	// Build request
	url := "https://api.fonnte.com/send"
	payload := map[string]interface{}{
		"target":  phoneNumber,
		"message": message,
	}

	jsonData, _ := json.Marshal(payload)

	req, err := http.NewRequest("POST", url, bytes.NewBuffer(jsonData))
	if err != nil {
		log.Printf("❌ Fonnte request error: %v", err)
		return err
	}

	// Set headers
	req.Header.Set("Authorization", fontneToken)
	req.Header.Set("Content-Type", "application/json")

	// Send request
	client := &http.Client{}
	resp, err := client.Do(req)
	if err != nil {
		log.Printf("❌ Fonnte send error: %v", err)
		return err
	}
	defer resp.Body.Close()

	// Read response
	body, _ := io.ReadAll(resp.Body)
	log.Printf("📨 Fonnte Response Status: %d", resp.StatusCode)
	log.Printf("📨 Fonnte Response Body: %s", string(body))

	// Check status
	if resp.StatusCode != 200 && resp.StatusCode != 201 {
		log.Printf("❌ Fonnte API error (status %d): %s", resp.StatusCode, string(body))
		return fmt.Errorf("Fonnte error: %s", string(body))
	}

	// Parse response
	var result map[string]interface{}
	json.Unmarshal(body, &result)

	if status, ok := result["status"].(bool); ok && status {
		log.Printf("✅ Fonnte: WhatsApp sent successfully to %s", phoneNumber)
		return nil
	}

	log.Printf("⚠️ Fonnte: Response tidak success - %v", result)
	if reason, ok := result["reason"].(string); ok {
		return fmt.Errorf("Fontte error: %s", reason)
	}
	return fmt.Errorf("Fontte error: message not sent")
}

// ================= TWILIO METHOD (FALLBACK) =================

func SendWhatsAppViaTwilio(phoneNumber string, message string) error {
	log.Println("📲 Menggunakan Twilio API (fallback)")

	// Get Twilio config at runtimeR
	_, twilioSID, twilioToken, twilioFrom := getWhatsAppConfig()

	// Format nomor: harus dengan +62 prefix
	if !strings.HasPrefix(phoneNumber, "+") {
		if strings.HasPrefix(phoneNumber, "62") {
			phoneNumber = "+" + phoneNumber
		} else if strings.HasPrefix(phoneNumber, "0") {
			phoneNumber = "+62" + phoneNumber[1:]
		} else {
			phoneNumber = "+62" + phoneNumber
		}
	}

	// Build request ke Twilio API
	urlStr := fmt.Sprintf(
		"https://api.twilio.com/2010-04-01/Accounts/%s/Messages.json",
		twilioSID,
	)

	// Prepare form data
	formData := map[string]string{
		"From": "whatsapp:" + twilioFrom,
		"To":   "whatsapp:" + phoneNumber,
		"Body": message,
	}

	// Convert to form-urlencoded
	data := make([]byte, 0)
	for k, v := range formData {
		data = append(data, []byte(k+"="+v+"&")...)
	}
	if len(data) > 0 {
		data = data[:len(data)-1]
	}

	// Send request
	req, err := http.NewRequest("POST", urlStr, bytes.NewBuffer(data))
	if err != nil {
		log.Printf("❌ Twilio request error: %v", err)
		return err
	}

	// Set headers
	req.SetBasicAuth(twilioSID, twilioToken)
	req.Header.Add("Content-Type", "application/x-www-form-urlencoded")

	// Send
	client := &http.Client{}
	resp, err := client.Do(req)
	if err != nil {
		log.Printf("❌ Twilio send error: %v", err)
		return err
	}
	defer resp.Body.Close()

	// Read response
	body, _ := io.ReadAll(resp.Body)

	// Check status code
	if resp.StatusCode != 201 && resp.StatusCode != 200 {
		log.Printf("❌ Twilio API error: %s", string(body))
		return fmt.Errorf("Twilio error: %s", string(body))
	}

	// Log success
	var response map[string]interface{}
	json.Unmarshal(body, &response)
	log.Printf("✅ Twilio: WhatsApp sent successfully to %s", phoneNumber)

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
