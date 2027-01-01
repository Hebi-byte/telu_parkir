CREATE OR REPLACE FUNCTION public.enforce_violation_report_integrity()
RETURNS TRIGGER AS $$
BEGIN
  IF NOT public.is_staff() THEN
    NEW.status := 'pending';
    NEW.points_applied := 0;
    NEW.priority := false;

    -- Jangan percaya vehicle_id dan offender_id dari client.
    -- Keduanya akan ditentukan ulang berdasarkan nomor polisi.
    NEW.vehicle_id := NULL;
    NEW.offender_id := NULL;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER
SET search_path = '';