import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL || 'https://ihkprujdcvvnakonsnva.supabase.co'
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY || 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imloa3BydWpkY3Z2bmFrb25zbnZhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDA5Mzg4MTMsImV4cCI6MjA1NjUxNDgxM30.placeholder'

export const supabase = createClient(supabaseUrl, supabaseAnonKey)
