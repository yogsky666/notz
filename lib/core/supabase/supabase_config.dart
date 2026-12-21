/// Konfigurasi Supabase untuk build rilis.
/// Key ini aman karena Supabase anon key dirancang untuk sisi klien,
/// dan keamanan data dijaga oleh Row Level Security di database.
class SupabaseConfig {
  static const String url = 'https://xdfoffnjhunfrvhomkmz.supabase.co';
  static const String anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhkZm9mZm5qaHVuZnJ2aG9ta216Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTc2NTUwNTgsImV4cCI6MjExMzIzMTA1OH0.z-JjzAKI1O3jr__PmzJBzJtjhzt_GELguyZ0-V5SqsY';
}
