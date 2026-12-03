# Anas Hussain — Portfolio (Flutter Web, Clean Architecture)

## Chalane ka tareeqa
Flutter stable (3.50.1 ke against check hua) install karke:

```bash
flutter pub get
flutter run -d chrome
flutter test
flutter build web --release        # output: build/web
```

Database ke saath: `cp .env.example .env`, values bharein, phir har command mein
`--dart-define-from-file=.env` lagayein.

## Aap ko kya edit karna hai
| Kya | File |
|---|---|
| Email, WhatsApp number, social links | `lib/core/config/site_config.dart` |
| Apps (name, tagline, logo, screenshots, case study), steps, FAQ | `lib/features/portfolio/data/portfolio_content.dart` |
| Call ke din aur time | `availability.dart` **aur** `001_bookings.sql` (dono) |
| Photo | `assets/images/portrait.webp`, `avatar.webp` |

Logo: file `assets/products/` mein rakhein, phir `logo: 'assets/products/x.webp'`.
Screenshots: `screens: [...]` (max 3). Email/links khali hon to email chhupa rehta
hai aur social icons band (dim) dikhte hain.

## Structure
```
lib/core            config, theme, shared widgets, browser bridge
lib/features/portfolio   domain, data (content), presentation
lib/features/booking     domain (pure Dart), data (Supabase / manual), presentation
```

## Database (Supabase)
1. supabase.com par project banayein.
2. SQL Editor mein `supabase/migrations/001_bookings.sql` run karein.
3. Project URL aur anon/publishable key `.env` mein daalein. **service_role key kabhi nahi.**
4. Bookings aap Table Editor -> `bookings` mein dekhenge. Cancel karne ke liye
   `status` ko `cancelled` karein, slot dobara khul jayega.

## WhatsApp alert (Meta WhatsApp Cloud API)
1. developers.facebook.com par app banayein, WhatsApp add karein; Phone Number ID aur
   permanent (system user) token lein.
2. WhatsApp Manager mein *Utility* template `new_booking` (language `en`) banayein:
   > You have a new discovery call booking.
   > Name: {{1}}
   > Email: {{2}}
   > Time: {{3}}
   > Details: {{4}}
   > Open your dashboard to manage it.
3. Supabase CLI:
```bash
supabase functions deploy notify-whatsapp --no-verify-jwt
supabase secrets set WEBHOOK_SECRET=<lamba random text> WHATSAPP_TOKEN=... \
  WHATSAPP_PHONE_NUMBER_ID=... WHATSAPP_TO=923001234567
```
4. Dashboard -> Database -> Webhooks: table `bookings`, event `INSERT`, function ka URL,
   header `x-webhook-secret: <wohi secret>`.

Meta ke steps, pricing aur API version badal sakte hain: unki current docs dekhein.
`WHATSAPP_API_VERSION` secret se version set ho sakta hai.

## Deploy
GitHub par push karein; `.github/workflows/deploy.yml` analyze, test, build karke
GitHub Pages par publish karta hai.

## Security
- Public key se table na parh sakte hain na badal sakte hain; sirf do functions.
- Server khud time, fields, double booking aur limits (2 upcoming per email,
  10 bookings per hour) check karta hai.
- Email verify nahi hoti aur CAPTCHA nahi hai. Spam aaye to Cloudflare Turnstile lagayein.
- Meeting link / confirmation email automatic nahi: aap khud bhejenge.

## Apps add karna
`portfolio_content.dart` mein khali `Product()` slot mein `name`, `tagline`, `tech`, `tags`, `facts`, `accent` (rang), `logo`, `screens`, `problem`, `solution`, `delivered` bharein. Case study button tabhi chalta hai jab `name` aur `problem` bhare hon. Sirf sachi details likhein.
