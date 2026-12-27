# Gift Card App

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![NestJS](https://img.shields.io/badge/NestJS-E0234E?style=flat-square&logo=nestjs&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white)
![React](https://img.shields.io/badge/React-20232A?style=flat-square&logo=react&logoColor=white)

A QR-based digital gift card system. Merchants offer gift cards, people send personalised cards from a mobile app, and each card carries its own QR code for the shop to scan.

It has three parts: a Flutter app for customers, a React panel for admins, and a NestJS backend split into eight services.

![The app's home, merchants, profile and card QR screens](docs/images/app.jpg)

## Features

**Mobile app**

- Sign up with a mobile number and a one-time code
- Choose a merchant, a design, an amount and a message, and check out several cards in one cart
- Pick the recipient from contacts, by number, or by scanning their profile QR code
- See cards received and sent, with the QR code for each one
- Use the app in English, Sinhala or Tamil

**Admin panel**

- Manage merchants, card categories and card designs
- Look up customers, gift cards and transactions, with search and filters
- Read complaints and ratings

## How the QR codes work

![From buying a gift card to showing its QR code in the shop](docs/images/how-it-works.svg)

1. **Find the recipient.** Every user has a profile QR code. The sender scans it instead of typing a phone number.
2. **Buy the card.** At checkout, the gift card service gives the card a unique QR code and an expiry date.
3. **Receive it.** The card appears in the recipient's app, and they get a notification.
4. **Show it in the shop.** The recipient opens the card and taps **Redeem card** to show the QR code.

## Admin panel

![Gift card list in the admin panel](docs/images/admin-giftcards.jpg)

![Gift card categories and their designs](docs/images/admin-categories.jpg)

The people and orders in the screenshots are sample data.

## Tech stack

| Part | Technology |
|---|---|
| Mobile app | Flutter, Dart |
| Admin panel | React 19, Tailwind CSS |
| Backend | NestJS microservices, TypeScript, TypeORM |
| Database | MySQL, one database for each service |
| Sign-in | JSON Web Tokens, bcrypt password hashes, one-time codes |

## Project structure

```text
admin/       React admin panel
backend/     NestJS services, and their databases in Database/
frontend/    Flutter app
```

| Service | HTTP port | Database |
|---|---|---|
| log-service | 3000 | `enig_giftcard_logs` |
| user-service | 3001 | `enig_giftcard_user` |
| merchant-service | 3002 | `enig_giftcard_merchant` |
| giftcard-service | 3003 | `enig_giftcard` |
| transaction-service | 3004 | `enig_giftcard_transactions` |
| notification-service | 3006 | `enig_giftcard_notifications` |
| admin-service | 3007 | `enig_giftcard_admin` |
| complaint-service | 3008 | `enig_giftcard_complaint` |

## Run it

You need Node.js 20+, MySQL 8 and Flutter 3.32.

### 1. Databases

Create the eight databases in the table above. Then import the file with the same name from `backend/Database` into each one:

```bash
mysql -u root -p -e "CREATE DATABASE enig_giftcard"
mysql -u root -p enig_giftcard < backend/Database/enig_giftcard.sql
```

### 2. Services

Add a `.env` file to each folder in `backend`, with the database name from the table:

```env
DB_HOST=localhost
DB_PORT=3306
DB_USERNAME=root
DB_PASSWORD=your-password
DB_NAME=enig_giftcard
JWT_SECRET=a-long-random-value
JWT_EXPIRES_IN=1d
MERCHANT_SERVICE_PORT=8082
```

Then start each service in its own terminal, with `log-service` first:

```bash
cd backend/log-service
npm install
npm run start:dev
```

### 3. Admin panel

Create the first admin:

```bash
curl -X POST http://localhost:3007/admin/register -H "Content-Type: application/json" -d '{"first_name":"Admin","last_name":"User","email":"admin@example.com","password":"choose-a-password","role":"superadmin"}'
```

Then start the panel:

```bash
cd admin
npm install
PORT=4000 npm start
```

Open http://localhost:4000. In PowerShell, set the port first with `$env:PORT = 4000`.

### 4. Mobile app

```bash
cd frontend
flutter pub get
flutter run
```

On a phone or an emulator, change `localhost` in `frontend/lib/services/base_url.dart` to your computer's IP address.

One-time codes are not sent by SMS or email in this setup. They are saved in the `otp` column of the user and admin databases.

## Still to do

- Let a merchant scan a card and mark it as redeemed
- Check the sign-in token on every API route before using it outside a local network

## Author

**[Dahami Sathsarani](https://github.com/DahamiSathsarani)**
