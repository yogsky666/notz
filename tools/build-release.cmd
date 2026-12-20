@echo off
REM Build AAB untuk Google Play Store
flutter build appbundle --release --dart-define=SUPABASE_URL=https://xdfoffnjhunfrvhomkmz.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhkZm9mZm5qaHVuZnJ2aG9ta216Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTc2NTUwNTgsImV4cCI6MjExMzIzMTA1OH0.z-JjzAKI1O3jr__PmzJBzJtjhzt_GELguyZ0-V5SqsY
echo.
echo Build selesai. File ada di build\app\outputs\bundle\release\app-release.aab
pause