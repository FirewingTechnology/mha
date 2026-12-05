import { Card, CardContent, CardHeader, CardTitle } from '../components/ui/card';
import { Shield, UserCheck } from 'lucide-react';

export default function RoleManagement() {
  const roles = [
    { name: "Super Admin", desc: "Full access to all systems including AI Command Center." },
    { name: "Operations Admin", desc: "Access to User Analytics, Ops Intelligence, and Broadcasts." },
    { name: "Finance Admin", desc: "Access to Finance Explorer and Refund Management." },
    { name: "Support Admin", desc: "Access to Support Tickets and Patient CRM." },
    { name: "Content Admin", desc: "Access to CMS Blogs, FAQs, and Assessments." }
  ];

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Role Management</h1>
          <p className="text-muted-foreground mt-1">Enterprise Role-Based Access Control (RBAC Policy Reference — Read-Only)</p>
        </div>
        <button
          disabled
          title="Admin provisioning is managed via backend CLI"
          className="bg-primary/50 text-primary-foreground px-4 py-2 rounded-md text-sm font-medium cursor-not-allowed opacity-70"
        >
          Provision via Backend
        </button>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
        {roles.map((r, i) => (
          <Card key={i} className={r.name === 'Super Admin' ? 'border-primary/50 bg-primary/5' : ''}>
            <CardHeader className="pb-2">
              <CardTitle className="flex items-center gap-2 text-lg">
                <Shield className={`w-5 h-5 ${r.name === 'Super Admin' ? 'text-primary' : 'text-muted-foreground'}`} />
                {r.name}
              </CardTitle>
            </CardHeader>
            <CardContent>
              <p className="text-sm text-muted-foreground mb-4 h-10">{r.desc}</p>
              <div className="flex items-center justify-between border-t pt-4">
                <div className="flex items-center gap-2 text-sm font-medium text-muted-foreground"><UserCheck className="w-4 h-4"/> Backend-enforced role</div>
                <span className="text-xs font-medium text-muted-foreground">Read-only</span>
              </div>
            </CardContent>
          </Card>
        ))}
      </div>
    </div>
  );
}
