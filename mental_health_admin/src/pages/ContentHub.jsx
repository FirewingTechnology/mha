import { useQuery } from '@tanstack/react-query';
import API from '../api/axios';
import { Card, CardContent, CardHeader, CardTitle } from '../components/ui/card';
import { FileText, Eye, BrainCircuit, BookOpen } from 'lucide-react';

export default function ContentHub() {
  const { data: blogs, isLoading, isError, refetch } = useQuery({
    queryKey: ['cmsBlogs'],
    queryFn: async () => {
      const res = await API.get('/api/admin/cms/blogs');
      return res.data.data;
    }
  });

  if (isLoading) return <div className="flex h-[50vh] items-center justify-center text-muted-foreground">Loading Content Hub...</div>;
  if (isError) return (
    <div className="flex h-[50vh] flex-col items-center justify-center gap-3 text-destructive">
      <p>Failed to load CMS content.</p>
      <button onClick={() => refetch()} className="px-4 py-2 rounded-md border text-sm text-foreground">Retry</button>
    </div>
  );

  const totalViews = Array.isArray(blogs) ? blogs.reduce((sum, b) => sum + (Number(b.views) || 0), 0) : 0;

  return (
    <div className="space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Content CMS</h1>
          <p className="text-muted-foreground mt-1">Manage Blogs, Articles, FAQs, and Assessments.</p>
        </div>
        <button disabled title="CMS write endpoints pending" className="bg-primary/50 text-primary-foreground px-4 py-2 rounded-md text-sm font-medium cursor-not-allowed opacity-70">Read-Only View</button>
      </div>

      <div className="grid gap-4 md:grid-cols-4">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Published Blogs</CardTitle>
            <FileText className="h-4 w-4 text-blue-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold">{blogs?.length || 0}</div></CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Total Views</CardTitle>
            <Eye className="h-4 w-4 text-emerald-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold">{totalViews.toLocaleString()}</div></CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Resources</CardTitle>
            <BookOpen className="h-4 w-4 text-amber-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold">—</div></CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Assessments</CardTitle>
            <BrainCircuit className="h-4 w-4 text-violet-500" />
          </CardHeader>
          <CardContent><div className="text-2xl font-bold">—</div></CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Content Library</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="relative w-full overflow-auto">
            <table className="w-full caption-bottom text-sm">
              <thead className="[&_tr]:border-b">
                <tr className="border-b transition-colors hover:bg-muted/50 data-[state=selected]:bg-muted">
                  <th className="h-12 px-4 text-left font-medium text-muted-foreground">Title</th>
                  <th className="h-12 px-4 text-left font-medium text-muted-foreground">Category</th>
                  <th className="h-12 px-4 text-left font-medium text-muted-foreground">Status</th>
                  <th className="h-12 px-4 text-left font-medium text-muted-foreground">Views</th>
                  <th className="h-12 px-4 text-left font-medium text-muted-foreground">Actions</th>
                </tr>
              </thead>
              <tbody>
                {blogs?.map((b, i) => (
                  <tr key={i} className="border-b transition-colors hover:bg-muted/50">
                    <td className="p-4 align-middle font-medium">{b.title}</td>
                    <td className="p-4 align-middle">{b.category}</td>
                    <td className="p-4 align-middle">
                      <span className={`px-2 py-1 rounded text-xs font-bold ${
                        b.status === 'PUBLISHED' ? 'bg-emerald-100 text-emerald-800' : 'bg-gray-100 text-gray-800'
                      }`}>{b.status}</span>
                    </td>
                    <td className="p-4 align-middle">{b.views}</td>
                    <td className="p-4 align-middle">
                      <span className="text-muted-foreground text-xs">View Only</span>
                    </td>
                  </tr>
                ))}
                {!blogs?.length && (
                  <tr><td colSpan="5" className="p-4 text-center text-muted-foreground">No content found.</td></tr>
                )}
              </tbody>
            </table>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
