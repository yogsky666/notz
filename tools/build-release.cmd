@echo off
REM Build APK Rilis untuk Notz
REM Key Supabase disuntikkan langsung ke dalam APK agar aplikasi mandiri.

set SUPABASE_URL=https://xdfoffnjhunfrvhomkmz.supabase.co
set SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhkZm9mZm5qaHVuZnJ2aG9ta216Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTc2NTUwNTgsImV4cCI6MjExMzIzMTA1OH0.z-JjzAKI1O3jr__PmzJBzJtjhzt_GELguyZ0-V5SqsY

flutter build apk --release --dart-define=SUPABASE_URL=%SUPABASE_URL% --dart-define=SUPABASE_ANON_KEY=%SUPABASE_ANON_KEY%

echo.
echo ==========================================
echo Build APK Rilis Selesai!
echo File ada di: build\app\outputs\flutter-apk\notz-v1.apk
echo ==========================================
pause