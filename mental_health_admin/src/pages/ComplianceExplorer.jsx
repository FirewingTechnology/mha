import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '../components/ui/card';
import { ShieldCheck, History, Lock } from 'lucide-react';
import { format, isValid } from 'date-fns';

export default function ComplianceExplorer() {
  const { data: auditLogs, isLoading: isAuditLoading } = useQuery({
    queryKey: ['complianceAuditLogs'],
    queryFn: async () => {
      const res = await API.get('/api/admin/compliance/audit-logs');
      return res.data.data;
    }
  });

  const { data: securityLogs, isLoading: isSecLoading } = useQuery({
    queryKey: ['complianceSecurityLogs'],
    queryFn: async () => {
      const res = await API.get('/api/admin/compliance/security-events');
      return res.data.data;
    }
  });

  if (isAuditLoading || isSecLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Loading Compliance Center...</div>;

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Compliance Center</h1>
          <p className="text-muted-foreground mt-1">Immutable audit trails for administrative actions.</p>
        </div>
        <div className="flex items-center gap-2 text-sm bg-blue-100 text-blue-800 px-3 py-1 rounded-full font-medium">
          <ShieldCheck className="w-4 h-4" /> SECaaS Logging Active
        </div>
      </div>

      <div className="grid gap-6 md:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2"><History className="w-5 h-5"/> Admin Audit Trail</CardTitle>
            <CardDescription>Records of all admin profile views, modifications, and refunds.</CardDescription>
          </CardHeader>
          <CardContent>
            <div className="relative w-full overflow-auto max-h-[400px]">
              <table className="w-full caption-bottom text-sm text-left">
                <thead className="[&_tr]:border-b sticky top-0 bg-card">
                  <tr className="border-b text-muted-foreground">
                    <th className="h-10 px-2 font-medium">Timestamp</th>
                    <th className="h-10 px-2 font-medium">Admin ID</th>
                    <th className="h-10 px-2 font-medium">Action</th>
                    <th className="h-10 px-2 font-medium">Target</th>
                  </tr>
                </thead>
                <tbody>
                  {auditLogs?.map((log, i) => (
                    <tr key={i} className="border-b transition-colors hover:bg-muted/50">
                      <td className="p-2 whitespace-nowrap">{log.timestamp && isValid(new Date(log.timestamp)) ? format(new Date(log.timestamp), 'MM/dd HH:mm') : 'N/A'}</td>
                      <td className="p-2">{log.adminId || 'System'}</td>
                      <td className="p-2 font-medium">{log.action}</td>
                      <td className="p-2">{log.resourceId}</td>
                    </tr>
                  ))}
                  {(!auditLogs || auditLogs.length === 0) && (
                    <tr><td colSpan="4" className="p-4 text-center text-muted-foreground">No audit logs found.</td></tr>
                  )}
                </tbody>
              </table>
            </div>
          </CardContent>
        </Card>

        <Card className="border-rose-200">
          <CardHeader>
            <CardTitle className="flex items-center gap-2 text-rose-700"><Lock className="w-5 h-5"/> Security Violations</CardTitle>
            <CardDescription>Failed logins, OTP abuse, and unauthorized access attempts.</CardDescription>
          </CardHeader>
          <CardContent>
            <div className="relative w-full overflow-auto max-h-[400px]">
              <table className="w-full caption-bottom text-sm text-left">
                <thead className="[&_tr]:border-b sticky top-0 bg-card">
                  <tr className="border-b text-muted-foreground">
                    <th className="h-10 px-2 font-medium">Timestamp</th>
                    <th className="h-10 px-2 font-medium">IP Address</th>
                    <th className="h-10 px-2 font-medium">Event Type</th>
                  </tr>
                </thead>
                <tbody>
                  {securityLogs?.map((log, i) => (
                    <tr key={i} className="border-b transition-colors hover:bg-muted/50">
                      <td className="p-2 whitespace-nowrap">{log.timestamp && isValid(new Date(log.timestamp)) ? format(new Date(log.timestamp), 'MM/dd HH:mm') : 'N/A'}</td>
                      <td className="p-2">{log.ipAddress}</td>
                      <td className="p-2 font-medium text-rose-700">{log.eventType}</td>
                    </tr>
                  ))}
                  {(!securityLogs || securityLogs.length === 0) && (
                    <tr><td colSpan="3" className="p-4 text-center text-muted-foreground">No security events found. Systems normal.</td></tr>
                  )}
                </tbody>
              </table>
            </div>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
