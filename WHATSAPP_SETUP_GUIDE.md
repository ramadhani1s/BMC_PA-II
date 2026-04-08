## WhatsApp Integration Setup - Complete Guide

Panduan lengkap untuk setup WhatsApp Business API menggunakan Twilio (Recommended)

---

## OPSI 1: TWILIO WHATSAPP API (RECOMMENDED)

### ✅ Keuntungan Twilio:
- Sandbox mode free (testing tanpa biaya)
- Production ready (scalable, reliable)
- Easy integration
- Good documentation
- Support for multiple media types
- Webhook untuk incoming messages

### 📋 Step-by-Step Setup

#### Step 1: Create Twilio Account
```
1. Go to https://www.twilio.com/try-twilio
2. Sign up with:
   - Email address
   - Password
   - Phone number (untuk verifikasi)
3. Verify email dan phone
4. Create new project:
   - Product: Programmable Messaging
   - Use case: Send notifications
```

#### Step 2: Get API Credentials
```
1. Go to Twilio Console: https://console.twilio.com
2. Find "Account SID" dan "Auth Token"
   - Account SID: ACxxxxxxxxxxxxxx (30 chars)
   - Auth Token: your_long_token_here
3. Keep these safe! Jangan share public!
4. Copy ke .env file Anda
```

#### Step 3: Setup WhatsApp Sandbox
```
1. Go to: https://console.twilio.com/messaging/whatsapp/sandbox
2. Anda akan dapat:
   - Twilio WhatsApp From number: +14155238886 (atau berbeda)
   - Sandbox Join Code: join XXXX-XXXX
3. Untuk test mode:
   - Pakai WhatsApp di phone pribadi
   - Kirim pesan ke Twilio number
   - Copy paste: "join XXXXXX-XXXX" (dari console)
   - Kirim ke +1415-523-8886
4. Setelah join, Anda bisa terima/kirim WhatsApp dari backend
```

#### Step 4: Setup Production WhatsApp Business Phone
```
Jika sudah ready production:

1. Go to Twilio Console → Messaging → WhatsApp
2. Click "Request WhatsApp Business Number"
3. Isi form:
   - Business name: Bimbel Bintang Muda Center
   - Business website: https://your-domain.com
   - Phone number: 62811234567 (nomor Anda)
   - Accept terms
4. Wait for approval (1-3 hari)
5. Setelah approve, update TWILIO_WHATSAPP_FROM di .env

Note: Production memerlukan:
- Twilio paid account
- Business verification di WhatsApp
- Rate limits (tergantung tier)
```

#### Step 5: Set Environment Variables

**Windows Command Prompt:**
```cmd
set TWILIO_ACCOUNT_SID=ACxxxxx...
set TWILIO_AUTH_TOKEN=your_token...
set TWILIO_WHATSAPP_FROM=+14155238886
```

**Windows PowerShell:**
```powershell
$env:TWILIO_ACCOUNT_SID = "ACxxxxx..."
$env:TWILIO_AUTH_TOKEN = "your_token..."
$env:TWILIO_WHATSAPP_FROM = "+14155238886"
```

**Atau buat .env file:**
```
# Di backend folder, buat .env:
TWILIO_ACCOUNT_SID=ACxxxxx...
TWILIO_AUTH_TOKEN=your_token...
TWILIO_WHATSAPP_FROM=+14155238886
```

**Cara load .env di Go:**
```bash
# Install godotenv
go get github.com/joho/godotenv

# Di main.go, tambahkan di awal:
import "github.com/joho/godotenv"

func init() {
  godotenv.Load()
}
```

#### Step 6: Test Integration

**Method 1: Via API (curl)**
```bash
curl -X POST https://api.twilio.com/2010-04-01/Accounts/ACxxxxx/Messages.json \
  -u "ACxxxxx:your_token" \
  --data-urlencode "From=whatsapp:+14155238886" \
  --data-urlencode "To=whatsapp:+62811234567" \
  --data-urlencode "Body=Halo, ini test dari Twilio!"
```

**Method 2: Via Backend (run aplikasi)**
```bash
cd backend
go run main.go payment.go whatsapp.go config/db.go
```

Cek console output:
```
🚀 Server berjalan di port :8080
📦 Payment endpoints aktif
💬 WhatsApp integration: ✓ Twilio configured

...
[GIN] POST   /api/generate-va
WhatsApp sent successfully to 62811234567. SID: SM1a2b3c4d5e6f7g8h
```

**Method 3: Test via API**
```bash
# 1. Register siswa
curl -X POST http://localhost:8080/api/register \
  -H "Content-Type: application/json" \
  -d '{
    "nama": "Test User",
    "email": "test@email.com",
    "password": "test123"
  }'

# Response: 
# {"message":"Register berhasil, tunggu verifikasi admin"}

# 2. Generate VA (dengan user_id dari register)
curl -X POST http://localhost:8080/api/generate-va \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 7,
    "amount": 6000000,
    "package_name": "Kelas 12",
    "payment_method": "bni_va",
    "phone_number": "62811234567"
  }'

# Response:
# {"message":"VA number berhasil dibuat",...}

# 3. Complete payment (admin verify)
# Cek WhatsApp message dikirim ke 62811234567!
curl -X PUT http://localhost:8080/api/complete-payment/7 \
  -H "Content-Type: application/json" \
  -d '{
    "admin_id": 1,
    "notes": "Transfer terverifikasi"
  }'
```

**Cek di WhatsApp phone Anda:**
```
Pesan yang diterima:

"Halo Test User, pembayaran Anda untuk Kelas 12 sebesar Rp 6000000 
telah dikonfirmasi! Akun Anda sudah aktif. Silakan login dengan 
email test@email.com. Selamat belajar di Bimbel Bintang Muda Center!"
```

---

## OPSI 2: WHATSAPP BUSINESS API LOKAL

Jika ingin setup WhatsApp Business API sendiri (lebih kompleks, tapi full control):

### Requirements:
- Node.js + Express
- WhatsApp Web library (wa-automate)
- Atau Docker image dari Twilio

### Quick Setup:

```bash
# 1. Clone atau download WhatsApp API service
git clone https://github.com/icloudud/WhatsApp-API.git

# 2. Install dependencies
npm install

# 3. Run service
npm start
# Service akan jalan di http://localhost:3000

# 4. Update backend .env
WHATSAPP_API_URL=http://localhost:3000/send

# 5. Update whatsapp.go untuk pakai SendWhatsAppNotificationLocal()
```

### Using Docker:

```bash
# Pull pre-built WhatsApp API image
docker pull icloudud/whatsapp-api

# Run container
docker run -p 3000:3000 icloudud/whatsapp-api

# Backend connect ke http://localhost:3000/send
```

### Pros/Cons:
✓ Full control
✓ Mungkin lebih murah jangka panjang
✗ Lebih kompleks setup
✗ Need to maintain server
✗ Testing lebih ribet
✗ Not as reliable as Twilio

---

## OPSI 3: NO WHATSAPP (DEVELOPMENT MODE)

Untuk development tanpa setup WhatsApp:

```bash
# Cukup jangan set environment variables
# System akan log ke console dan lanjut tanpa error

# Output:
# WARNING: Twilio credentials not set
# Message would be sent to 62811234567: Halo...
```

---

## TROUBLESHOOTING

### ❌ Error: "Twilio API error"

**Possible causes:**
1. Wrong Account SID / Auth Token
   - Solution: Copy lagi dari console, jangan ada space
   
2. Wrong phone number format
   - Solution: Harus format +62811234567 (dengan +)
   - Backend auto-convert: 62811234567 → +62811234567
   
3. Sandbox not verified
   - Solution: Go to Twilio console, join sandbox again
   
4. Rate limits exceeded
   - Solution: Tunggu, atau upgrade ke production account

### ❌ Error: "Message ID null"

**Solution:**
- Check WhatsApp number in sandbox is active
- Resend join message to Twilio number
- Try again

### ❌ WhatsApp message not received

**Check:**
1. Is phone number in notifications table correct?
2. Is message format valid (not exceeding 4096 chars)?
3. Check Twilio logs: https://console.twilio.com/messaging/logs
4. Try manual test via curl command above

---

## MESSAGE TEMPLATES

### Payment Confirmation
```
Halo {nama}, pembayaran Anda untuk {paket} sebesar Rp {amount} 
telah dikonfirmasi! Akun Anda sudah aktif. Silakan login dengan 
email {email}. Selamat belajar di Bimbel Bintang Muda Center!
```

### Registration Success
```
Halo {nama}, terima kasih telah mendaftar di Bimbel Bintang Muda Center! 
Akun Anda sedang diverifikasi admin. Kami akan mengirim notifikasi 
setelah proses verifikasi selesai. Terima kasih!
```

### Payment Pending (24 jam)
```
Halo {nama}, Anda memiliki 24 jam untuk menyelesaikan pembayaran 
sebesar Rp {amount}. VA Number: {va_number}. 
Silakan transfer sebelum {deadline}. Jika ada pertanyaan hubungi admin.
```

### Account Rejected
```
Halo {nama}, mohon maaf akun Anda telah ditolak. Silakan hubungi 
admin melalui WhatsApp ini untuk informasi lebih lanjut. Terima kasih.
```

---

## PRODUCTION DEPLOYMENT

### ✅ Before Going Live:

1. **Get Production Number**
   - Request business number di Twilio console
   - Wait for approval
   - Update TWILIO_WHATSAPP_FROM

2. **Upgrade to Paid Account**
   - Free sandbox: 100 messages/day
   - Paid account: unlimited (dengan fee)

3. **Setup Monitoring**
   - Log all WhatsApp sends to DB
   - Alert if send failure rate > 5%
   - Monitor Twilio account balance

4. **Message Customization**
   - Use real package names (from database)
   - Use real amounts (from payment_transactions)
   - Use real deadlines

5. **Backup Notification**
   - Setup email as fallback jika WhatsApp gagal
   - Or SMS via Twilio SMS API

6. **Business Verification**
   - Verify business dengan WhatsApp Business verification
   - Get green verified badge
   - Increased message limits

7. **Rate Limiting**
   - Monitor sends per user per day
   - Implement cooldown untuk repeated sends
   - Alert if unusual pattern detected

---

## HELPFUL LINKS

- Twilio Free Trial: https://www.twilio.com/try-twilio
- Twilio Console: https://console.twilio.com
- WhatsApp Sandbox: https://console.twilio.com/messaging/whatsapp/sandbox
- API docs: https://www.twilio.com/docs/whatsapp/api
- Message API: https://www.twilio.com/docs/sms/api/message-resource
- Go SDK: https://github.com/twilio/twilio-go
- Status Codes: https://www.twilio.com/docs/api/errors

---

## QUICK REFERENCE

```
Account SID: ACxxxxxxxxxxxxx (30 chars)
Auth Token: Long_string_of_characters
From: +14155238886 (Twilio WhatsApp number)
To: +62811234567 (Customer WhatsApp number)
API Endpoint: https://api.twilio.com/2010-04-01/Accounts/{SID}/Messages.json
SDK: go get github.com/twilio/twilio-go
```

---

## TESTING CHECKLIST

✓ Test 1: Manual Test via Curl
- Run curl command above
- Check message received on phone

✓ Test 2: Via API Call
- Call POST /api/generate-va
- Call PUT /api/complete-payment
- Check WhatsApp message

✓ Test 3: Multiple Recipients
- Test dengan 5 nomor berbeda
- Verify semua terima message

✓ Test 4: Special Characters
- Test dengan emoji: "Halo 👋"
- Test dengan Indonesian: "Halo, bagaimana kabar Anda?"
- Test dengan numbers: "Rp 4.500.000"

✓ Test 5: Long Message
- Test dengan message ~1000 chars
- Verify tersegmentasi dengan benar

✓ Test 6: Error Handling
- Test dengan nomor invalid
- Test dengan token expired
- Verify error handling & logging

---

## COST ESTIMATION

### Twilio Pricing:
- Free: 100 messages/month (sandbox only)
- Pay-as-you-go: $0.0079 per inbound, $0.0088 per outbound message (US)
- For Indonesia, check current rates at Twilio pricing

### Estimated Monthly Cost (1000 students):
- Average 2 messages per student per month
- 2000 messages × $0.0088 = ~$17.60/month (very cheap!)
- Plus Twilio account fee (if any)

---

Need help? Check Twilio support atau baca official docs! 📚
