'use client';

import { useQuery } from '@tanstack/react-query';
import { createClient } from '@/lib/supabase/client';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Activity, MapPin, Bell, TrendingUp, AlertCircle } from 'lucide-react';

export default function DashboardPage() {
  const supabase = createClient();

  const { data: locations, isLoading: locationsLoading } = useQuery({
    queryKey: ['locations'],
    queryFn: async () => {
      const { data, error } = await supabase
        .from('locations')
        .select('id, name, code, district, type')
        .eq('is_active', true)
        .order('district');
      if (error) throw error;
      return data;
    },
  });

  const { data: latestReadings } = useQuery({
    queryKey: ['latest-readings'],
    queryFn: async () => {
      const { data, error } = await supabase
        .from('air_quality_readings')
        .select(`
          id,
          pm25,
          pm10,
          aqi,
          aqi_category,
          recorded_at,
          location:locations(name, code, district)
        `)
        .order('recorded_at', { ascending: false })
        .limit(10);
      if (error) throw error;
      return data;
    },
    enabled: !!locations?.length,
  });

  const { data: alerts } = useQuery({
    queryKey: ['alerts'],
    queryFn: async () => {
      const { data, error } = await supabase
        .from('alerts')
        .select('id, alert_type, severity, title, is_acknowledged')
        .order('created_at', { ascending: false })
        .limit(5);
      if (error) throw error;
      return data;
    },
  });

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold tracking-tight text-slate-900 sm:text-3xl">
          Dashboard
        </h1>
        <p className="mt-1 text-slate-600">
          Chhattisgarh environmental compliance & monitoring
        </p>
      </div>

      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        <Card className="border-slate-200 transition-shadow hover:shadow-md">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium text-slate-600">
              Monitoring Stations
            </CardTitle>
            <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-emerald-100">
              <MapPin className="h-4 w-4 text-emerald-600" />
            </div>
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-slate-900">{locations?.length ?? 0}</div>
            <p className="text-xs text-slate-500">Active locations</p>
          </CardContent>
        </Card>
        <Card className="border-slate-200 transition-shadow hover:shadow-md">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium text-slate-600">
              Latest Readings
            </CardTitle>
            <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-sky-100">
              <Activity className="h-4 w-4 text-sky-600" />
            </div>
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-slate-900">{latestReadings?.length ?? 0}</div>
            <p className="text-xs text-slate-500">Recent AQ records</p>
          </CardContent>
        </Card>
        <Card className="border-slate-200 transition-shadow hover:shadow-md">
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium text-slate-600">Active Alerts</CardTitle>
            <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-amber-100">
              <Bell className="h-4 w-4 text-amber-600" />
            </div>
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-slate-900">
              {alerts?.filter((a) => !a.is_acknowledged).length ?? 0}
            </div>
            <p className="text-xs text-slate-500">Unacknowledged</p>
          </CardContent>
        </Card>
      </div>

      <div className="grid gap-6 lg:grid-cols-2">
        <Card className="border-slate-200">
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <TrendingUp className="h-5 w-5 text-emerald-600" />
              Recent Air Quality
            </CardTitle>
            <CardDescription>Latest readings by station</CardDescription>
          </CardHeader>
          <CardContent>
            {latestReadings?.length ? (
              <ul className="space-y-3">
                {latestReadings.slice(0, 5).map((r) => (
                  <li
                    key={r.id}
                    className="flex items-center justify-between rounded-lg border border-slate-100 bg-slate-50/50 p-3 transition-colors hover:bg-slate-50"
                  >
                    <div>
                      <p className="font-medium text-slate-900">
                        {r.location?.name ?? r.location_id}
                      </p>
                      <p className="text-xs text-slate-500">
                        {r.location?.district} · PM2.5: {r.pm25} µg/m³
                      </p>
                    </div>
                    <span
                      className={`rounded-full px-2.5 py-1 text-xs font-medium ${
                        r.aqi_category === 'Good'
                          ? 'bg-emerald-100 text-emerald-700'
                          : r.aqi_category === 'Satisfactory'
                            ? 'bg-green-100 text-green-700'
                            : r.aqi_category === 'Moderate'
                              ? 'bg-amber-100 text-amber-700'
                              : 'bg-red-100 text-red-700'
                      }`}
                    >
                      {r.aqi} ({r.aqi_category})
                    </span>
                  </li>
                ))}
              </ul>
            ) : locationsLoading ? (
              <div className="space-y-3">
                {[1, 2, 3].map((i) => (
                  <div key={i} className="h-16 animate-pulse rounded-lg bg-slate-100" />
                ))}
              </div>
            ) : (
              <div className="flex flex-col items-center justify-center rounded-lg border border-dashed border-slate-200 py-12 text-center">
                <Activity className="mb-3 h-12 w-12 text-slate-300" />
                <p className="text-sm font-medium text-slate-600">No readings yet</p>
                <p className="mt-1 text-xs text-slate-500">
                  Air quality data will appear here once stations report.
                </p>
              </div>
            )}
          </CardContent>
        </Card>

        <Card className="border-slate-200">
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <AlertCircle className="h-5 w-5 text-amber-600" />
              Alerts
            </CardTitle>
            <CardDescription>Environmental alerts</CardDescription>
          </CardHeader>
          <CardContent>
            {alerts?.length ? (
              <ul className="space-y-3">
                {alerts.map((a) => (
                  <li
                    key={a.id}
                    className={`flex items-center justify-between rounded-lg border p-3 ${
                      a.is_acknowledged
                        ? 'border-slate-100 bg-slate-50/50 opacity-75'
                        : 'border-amber-100 bg-amber-50/30'
                    }`}
                  >
                    <div>
                      <p className="font-medium text-slate-900">{a.title}</p>
                      <p className="text-xs capitalize text-slate-500">
                        {a.alert_type} · {a.severity}
                      </p>
                    </div>
                    {a.is_acknowledged && (
                      <span className="rounded-full bg-slate-200 px-2 py-0.5 text-xs text-slate-600">
                        Acknowledged
                      </span>
                    )}
                  </li>
                ))}
              </ul>
            ) : (
              <div className="flex flex-col items-center justify-center rounded-lg border border-dashed border-slate-200 py-12 text-center">
                <Bell className="mb-3 h-12 w-12 text-slate-300" />
                <p className="text-sm font-medium text-slate-600">No alerts</p>
                <p className="mt-1 text-xs text-slate-500">
                  All clear. New alerts will appear here.
                </p>
              </div>
            )}
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
