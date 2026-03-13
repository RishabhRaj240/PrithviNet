-- PrithviNet: Seed data - Realistic Chhattisgarh environmental data
-- Districts, monitoring stations, and sample readings
-- Coordinates are approximate for Chhattisgarh cities

-- Reset sequences / clear for fresh seed (optional - comment out if appending)
-- TRUNCATE organizations, locations, air_quality_readings, compliance_records, alerts RESTART IDENTITY CASCADE;

-- Organizations
INSERT INTO public.organizations (id, name, type, registration_number, contact_email, district) VALUES
  ('11111111-1111-1111-1111-111111111101', 'Chhattisgarh Environment Conservation Board', 'regulatory', 'CECB/CG/2010', 'cecb@cg.gov.in', 'Raipur'),
  ('11111111-1111-1111-1111-111111111102', 'Korba Power & Steel Industries Ltd', 'industry', 'CG/IND/2015/KOR-001', 'compliance@korba-power.in', 'Korba'),
  ('11111111-1111-1111-1111-111111111103', 'Bhilai Steel Plant - SAIL', 'industry', 'CG/IND/1960/BSP-001', 'env@bhilaisteel.in', 'Durg'),
  ('11111111-1111-1111-1111-111111111104', 'Raipur Municipal Corporation', 'monitoring_agency', 'RMC/AMB/2001', 'airquality@raipur.gov.in', 'Raipur'),
  ('11111111-1111-1111-1111-111111111105', 'Raigarh Mining Corp Pvt Ltd', 'industry', 'CG/IND/2012/RGR-045', 'env@raigarhmines.in', 'Raigarh');

-- Monitoring locations (Chhattisgarh coordinates - lat, lng)
-- Raipur: 21.2514° N, 81.6296° E
-- Bilaspur: 22.0735° N, 82.1430° E
-- Korba: 22.3458° N, 82.6963° E
-- Bhilai: 21.2092° N, 81.4285° E
-- Raigarh: 21.8974° N, 83.3961° E
-- Durg: 21.1927° N, 81.2875° E
-- Ambikapur: 23.1185° N, 83.1952° E
-- Jagdalpur: 19.0791° N, 82.0338° E

INSERT INTO public.locations (id, organization_id, name, code, type, district, sub_district, coordinates, altitude_m, is_active) VALUES
  -- Raipur stations
  ('22222222-2222-2222-2222-222222222201', '11111111-1111-1111-1111-111111111104', 'Raipur Civil Lines CAAQMS', 'RP-CL-01', 'ambient', 'Raipur', 'Raipur', ST_GeogFromText('SRID=4326;POINT(81.6296 21.2514)'), 298, true),
  ('22222222-2222-2222-2222-222222222202', '11111111-1111-1111-1111-111111111104', 'Raipur Telibandha CAAQMS', 'RP-TB-02', 'ambient', 'Raipur', 'Raipur', ST_GeogFromText('SRID=4326;POINT(81.6120 21.2680)'), 295, true),
  ('22222222-2222-2222-2222-222222222203', '11111111-1111-1111-1111-111111111104', 'Raipur Pandri Industrial', 'RP-PI-03', 'monitoring_station', 'Raipur', 'Pandri', ST_GeogFromText('SRID=4326;POINT(81.6450 21.2350)'), 292, true),
  -- Korba (industrial hub - power plants, aluminum)
  ('22222222-2222-2222-2222-222222222204', '11111111-1111-1111-1111-111111111102', 'Korba SECL Colony CAAQMS', 'KB-SC-01', 'ambient', 'Korba', 'Korba', ST_GeogFromText('SRID=4326;POINT(82.6963 22.3458)'), 252, true),
  ('22222222-2222-2222-2222-222222222205', '11111111-1111-1111-1111-111111111102', 'Korba Thermal Power Station', 'KB-TPS-02', 'industry_site', 'Korba', 'Pali', ST_GeogFromText('SRID=4326;POINT(82.7200 22.3200)'), 248, true),
  -- Bhilai / Durg
  ('22222222-2222-2222-2222-222222222206', '11111111-1111-1111-1111-111111111103', 'Bhilai Sector-1 Ambient', 'BH-S1-01', 'ambient', 'Durg', 'Bhilai', ST_GeogFromText('SRID=4326;POINT(81.4285 21.2092)'), 297, true),
  ('22222222-2222-2222-2222-222222222207', '11111111-1111-1111-1111-111111111103', 'Bhilai Steel Plant Stack Monitoring', 'BH-SP-02', 'industry_site', 'Durg', 'Bhilai', ST_GeogFromText('SRID=4326;POINT(81.4350 21.2150)'), 299, true),
  -- Raigarh (mining)
  ('22222222-2222-2222-2222-222222222208', '11111111-1111-1111-1111-111111111105', 'Raigarh GMDC Colony', 'RG-GC-01', 'ambient', 'Raigarh', 'Raigarh', ST_GeogFromText('SRID=4326;POINT(83.3961 21.8974)'), 215, true),
  -- Bilaspur
  ('22222222-2222-2222-2222-222222222209', '11111111-1111-1111-1111-111111111101', 'Bilaspur Collectorate CAAQMS', 'BL-COL-01', 'background', 'Bilaspur', 'Bilaspur', ST_GeogFromText('SRID=4326;POINT(82.1430 22.0735)'), 262, true),
  -- Ambikapur, Jagdalpur (cleaner baseline)
  ('22222222-2222-2222-2222-22222222220a', '11111111-1111-1111-1111-111111111101', 'Ambikapur Forest CAAQMS', 'AB-FOR-01', 'background', 'Surguja', 'Ambikapur', ST_GeogFromText('SRID=4326;POINT(83.1952 23.1185)'), 623, true),
  ('22222222-2222-2222-2222-22222222220b', '11111111-1111-1111-1111-111111111101', 'Jagdalpur CAAQMS', 'JD-AMB-01', 'background', 'Bastar', 'Jagdalpur', ST_GeogFromText('SRID=4326;POINT(82.0338 19.0791)'), 552, true);

-- Air quality readings - last 30 days, hourly samples for key stations
-- PM2.5 in µg/m³, AQI as per Indian NAQI
-- Realistic Chhattisgarh patterns: higher in industrial (Korba, Bhilai), moderate in Raipur, lower in forest (Ambikapur, Jagdalpur)
DO $$
DECLARE
  loc RECORD;
  t TIMESTAMPTZ;
  pm25_val NUMERIC;
  pm10_val NUMERIC;
  aqi_val INT;
  aqi_cat TEXT;
  base_pm25 NUMERIC;
  base_pm10 NUMERIC;
BEGIN
  FOR loc IN SELECT id, code, district FROM public.locations WHERE is_active = true LIMIT 6
  LOOP
    base_pm25 := CASE
      WHEN loc.code LIKE 'KB-%' THEN 55
      WHEN loc.code LIKE 'BH-%' THEN 52
      WHEN loc.code LIKE 'RP-%' THEN 48
      WHEN loc.code LIKE 'RG-%' THEN 45
      WHEN loc.code LIKE 'BL-%' THEN 42
      ELSE 35
    END;
    base_pm10 := base_pm25 * 1.6;

    FOR i IN 0..719 LOOP  -- 30 days * 24 hours
      t := date_trunc('hour', now()) - (i || ' hours')::interval;
      pm25_val := base_pm25 + (random() * 30 - 10);
      pm25_val := GREATEST(12, LEAST(350, pm25_val));
      pm10_val := base_pm10 + (random() * 40 - 15);
      pm10_val := GREATEST(20, LEAST(500, pm10_val));

      aqi_val := CASE
        WHEN pm25_val <= 30 THEN 50 + (pm25_val / 30.0 * 50)::int
        WHEN pm25_val <= 60 THEN 100 + ((pm25_val - 30) / 30.0 * 50)::int
        WHEN pm25_val <= 90 THEN 200 + ((pm25_val - 60) / 30.0 * 50)::int
        WHEN pm25_val <= 120 THEN 300 + ((pm25_val - 90) / 30.0 * 50)::int
        ELSE LEAST(500, 400 + ((pm25_val - 120) / 80.0 * 100)::int)
      END;

      aqi_cat := CASE
        WHEN aqi_val <= 50 THEN 'Good'
        WHEN aqi_val <= 100 THEN 'Satisfactory'
        WHEN aqi_val <= 200 THEN 'Moderate'
        WHEN aqi_val <= 300 THEN 'Poor'
        WHEN aqi_val <= 400 THEN 'Very Poor'
        ELSE 'Severe'
      END;

      INSERT INTO public.air_quality_readings (location_id, recorded_at, pm25, pm10, no2, so2, o3, aqi, aqi_category, temperature_c, humidity_pct)
      VALUES (
        loc.id, t, ROUND(pm25_val::numeric, 1), ROUND(pm10_val::numeric, 1),
        ROUND((20 + random() * 40)::numeric, 1), ROUND((5 + random() * 25)::numeric, 1),
        ROUND((25 + random() * 50)::numeric, 1), aqi_val, aqi_cat,
        ROUND((22 + random() * 12)::numeric, 1), ROUND((45 + random() * 40)::numeric, 1)
      );
    END LOOP;
  END LOOP;
END $$;

-- Compliance records
INSERT INTO public.compliance_records (organization_id, location_id, record_type, status, description, deadline, submitted_at) VALUES
  ('11111111-1111-1111-1111-111111111102', '22222222-2222-2222-2222-222222222205', 'consent', 'compliant', 'Consent to Operate renewed for FY 2024-25', '2025-03-31', now() - '45 days'),
  ('11111111-1111-1111-1111-111111111103', '22222222-2222-2222-2222-222222222207', 'inspection', 'compliant', 'Quarterly stack emission inspection passed', NULL, now() - '20 days'),
  ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222208', 'consent', 'pending', 'CTO renewal due - documents under review', '2024-04-30', NULL),
  ('11111111-1111-1111-1111-111111111102', NULL, 'violation', 'resolved', 'PM2.5 exceedance on 2024-02-10 - corrective action taken', NULL, now() - '30 days');

-- Alerts
INSERT INTO public.alerts (location_id, alert_type, severity, title, message, is_acknowledged) VALUES
  ('22222222-2222-2222-2222-222222222204', 'aqi_exceedance', 'medium', 'Korba AQI Moderate', '24-hr average AQI 156 (Moderate) - advisory for sensitive groups', false),
  ('22222222-2222-2222-2222-222222222202', 'pm25_spike', 'low', 'Raipur Telibandha PM2.5 spike', 'Brief PM2.5 spike to 78 µg/m³ during morning traffic', true),
  (NULL, 'compliance_deadline', 'high', 'CTO renewal due', 'Raigarh Mining Corp - CTO renewal deadline 30 Apr 2024', false);
