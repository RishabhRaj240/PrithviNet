/**
 * PrithviNet Shared Configuration
 * Environment variables - use NEXT_PUBLIC_ for client exposure
 */
module.exports = {
  supabase: {
    url: process.env.NEXT_PUBLIC_SUPABASE_URL || 'http://127.0.0.1:54321',
    anonKey: process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || '',
  },
};
