-- PrithviNet: Smart Environmental Compliance & Monitoring Platform
-- Core tables with PostGIS support

-- Organizations (industries, monitoring agencies, regulatory bodies)
CREATE TABLE public.organizations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('industry', 'monitoring_agency', 'regulatory', 'ngo')),
  registration_number TEXT,
  contact_email TEXT,
  contact_phone TEXT,
  address TEXT,
  district TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Monitoring locations/sites (with PostGIS)
CREATE TABLE public.locations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID REFERENCES public.organizations(id) ON DELETE SET NULL,
  name TEXT NOT NULL,
  code TEXT UNIQUE NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('monitoring_station', 'industry_site', 'ambient', 'background')),
  district TEXT NOT NULL,
  sub_district TEXT,
  coordinates GEOGRAPHY(POINT, 4326) NOT NULL,
  altitude_m NUMERIC,
  address TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_locations_coordinates ON public.locations USING GIST (coordinates);
CREATE INDEX idx_locations_district ON public.locations(district);
CREATE INDEX idx_locations_organization ON public.locations(organization_id);

-- Air quality readings (PM2.5, PM10, AQI, etc.)
CREATE TABLE public.air_quality_readings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  location_id UUID NOT NULL REFERENCES public.locations(id) ON DELETE CASCADE,
  recorded_at TIMESTAMPTZ NOT NULL,
  pm25 NUMERIC,
  pm10 NUMERIC,
  no2 NUMERIC,
  so2 NUMERIC,
  o3 NUMERIC,
  co NUMERIC,
  aqi INTEGER,
  aqi_category TEXT,
  temperature_c NUMERIC,
  humidity_pct NUMERIC,
  wind_speed_kmh NUMERIC,
  wind_direction_deg INTEGER,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_air_quality_location_time ON public.air_quality_readings(location_id, recorded_at DESC);
CREATE INDEX idx_air_quality_recorded_at ON public.air_quality_readings(recorded_at);

-- Compliance records for industries
CREATE TABLE public.compliance_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  location_id UUID REFERENCES public.locations(id) ON DELETE SET NULL,
  record_type TEXT NOT NULL CHECK (record_type IN ('inspection', 'consent', 'violation', 'closure', 'renewal')),
  status TEXT NOT NULL CHECK (status IN ('pending', 'compliant', 'non_compliant', 'under_review', 'resolved')),
  description TEXT,
  findings JSONB,
  deadline DATE,
  submitted_at TIMESTAMPTZ,
  resolved_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_compliance_org ON public.compliance_records(organization_id);
CREATE INDEX idx_compliance_status ON public.compliance_records(status);
CREATE INDEX idx_compliance_record_type ON public.compliance_records(record_type);

-- Environmental alerts
CREATE TABLE public.alerts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  location_id UUID REFERENCES public.locations(id) ON DELETE SET NULL,
  alert_type TEXT NOT NULL CHECK (alert_type IN ('aqi_exceedance', 'pm25_spike', 'compliance_deadline', 'violation', 'system')),
  severity TEXT NOT NULL CHECK (severity IN ('low', 'medium', 'high', 'critical')),
  title TEXT NOT NULL,
  message TEXT,
  metadata JSONB,
  is_acknowledged BOOLEAN DEFAULT false,
  acknowledged_at TIMESTAMPTZ,
  acknowledged_by UUID,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_alerts_location ON public.alerts(location_id);
CREATE INDEX idx_alerts_severity ON public.alerts(severity);
CREATE INDEX idx_alerts_created ON public.alerts(created_at DESC);
