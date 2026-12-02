import { useState, useEffect, useCallback } from 'react';
import API from '../../api/axios';
import { toast } from 'react-toastify';
import { CheckCircleIcon, XCircleIcon, TrashIcon } from '@heroicons/react/24/outline';

export default function ProfessionalList({ role, title, color }) {
  const [data, setData] = useState([]);
  const [loading, setLoading] = useState(true);

  const fetchData = useCallback(async () => {
    try {
      const res = await API.get(`/api/professionals/all?role=${role}&limit=100`);
      if (res.data.success) {
        setData(res.data.data);
      }
    } catch (err) {
      console.error(err);
      toast.error('Failed to load ' + title);
    } finally {
      setLoading(false);
    }
  }, [role, title]);

  useEffect(() => {
    const timer = setTimeout(() => {
      setLoading(true);
      fetchData();
    }, 0);
    return () => clearTimeout(timer);
  }, [fetchData]);

  const handleApprove = async (id, action) => {
    try {
      const res = await API.put('/api/admin/approve-professional', {
        professionalId: id,
        role: role,
        action: action
      });
      if (res.data.success) {
        toast.success(`Successfully ${action}d!`);
        fetchData();
      }
    } catch (err) {
      toast.error(err.response?.data?.message || 'Error processing request');
    }
  };

  const handleDelete = async (id) => {
    if(!window.confirm('Are you sure you want to delete this profile?')) return;
    try {
      let route = '';
      if(role === 'psychiatrist') route = `/api/doctor/${id}`;
      else route = `/api/counselors/${id}`;

      await API.delete(route);
      toast.success('Deleted successfully');
      fetchData();
    } catch (err) {
      console.error(err);
      toast.error('Failed to delete');
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <h1 className="text-3xl font-bold text-text-main">{title}</h1>
      </div>

      <div className="card overflow-hidden">
        {loading ? (
          <div className="p-8 text-center text-text-muted">Loading...</div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-bg-light border-b border-gray-100">
                  <th className="p-4 font-semibold text-text-muted text-sm uppercase tracking-wider">Name</th>
                  <th className="p-4 font-semibold text-text-muted text-sm uppercase tracking-wider">Contact</th>
                  <th className="p-4 font-semibold text-text-muted text-sm uppercase tracking-wider">Experience</th>
                  <th className="p-4 font-semibold text-text-muted text-sm uppercase tracking-wider">Status</th>
                  <th className="p-4 font-semibold text-text-muted text-sm uppercase tracking-wider">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100">
                {data.map((item) => {
                  const id = item.doctorId || item.counselorId || item.mentorId || item.businessCoachId || item.buddyId || item._id;
                  const isApproved = item.isApproved;
                  return (
                    <tr key={id} className="hover:bg-gray-50 transition-colors">
                      <td className="p-4">
                        <div className="flex items-center gap-3">
                          <div className={`w-10 h-10 rounded-full bg-${color}/10 text-${color} flex items-center justify-center font-bold`}>
                            {item.firstName?.[0]}{item.lastName?.[0]}
                          </div>
                          <div>
                            <p className="font-semibold text-text-main">{item.firstName} {item.lastName}</p>
                            <p className="text-xs text-text-muted">{item.designation || item.department || 'Professional'}</p>
                          </div>
                        </div>
                      </td>
                      <td className="p-4 text-sm text-text-muted">
                        <p>{item.email}</p>
                        <p>{item.phoneNumber}</p>
                      </td>
                      <td className="p-4 text-sm font-medium text-text-main">
                        {item.experienceYears} Years
                      </td>
                      <td className="p-4">
                        {isApproved ? (
                          <span className="bg-status-online/10 text-status-online px-3 py-1 rounded-full text-xs font-semibold border border-status-online/20">
                            Approved
                          </span>
                        ) : (
                          <span className="bg-status-break/10 text-status-break px-3 py-1 rounded-full text-xs font-semibold border border-status-break/20">
                            Pending
                          </span>
                        )}
                      </td>
                      <td className="p-4">
                        <div className="flex items-center gap-2">
                          {!isApproved ? (
                            <button onClick={() => handleApprove(id, 'approve')} className="p-2 text-secondary hover:bg-secondary/10 rounded-lg transition-colors" title="Approve">
                              <CheckCircleIcon className="w-5 h-5" />
                            </button>
                          ) : (
                            <button onClick={() => handleApprove(id, 'reject')} className="p-2 text-status-break hover:bg-status-break/10 rounded-lg transition-colors" title="Revoke Approval">
                              <XCircleIcon className="w-5 h-5" />
                            </button>
                          )}
                          <button onClick={() => handleDelete(id)} className="p-2 text-text-muted hover:bg-status-break/10 hover:text-status-break rounded-lg transition-colors" title="Delete">
                            <TrashIcon className="w-5 h-5" />
                          </button>
                        </div>
                      </td>
                    </tr>
                  )
                })}
                {data.length === 0 && (
                  <tr>
                    <td colSpan="5" className="p-8 text-center text-text-muted">No records found.</td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}
