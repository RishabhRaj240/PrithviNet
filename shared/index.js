/**
 * PrithviNet Shared Module
 */
const { createClient } = require('@supabase/supabase-js');

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || process.env.SUPABASE_URL || 'http://127.0.0.1:54321';
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || process.env.SUPABASE_ANON_KEY || '';

function getSupabaseClient(accessToken = null) {
  const options = {};
  if (accessToken) {
    options.global = { headers: { Authorization: `Bearer ${accessToken}` } };
  }
  return createClient(supabaseUrl, supabaseAnonKey, options);
}

module.exports = {
  getSupabaseClient,
  supabase: createClient(supabaseUrl, supabaseAnonKey),
};
