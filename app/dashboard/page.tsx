'use client';
import { useEffect, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { db, auth } from '../lib/firebase'; // Two dots because we are inside app/dashboard/
import { collection, onSnapshot, doc, updateDoc } from 'firebase/firestore';
import { signOut } from 'firebase/auth';
import { useRouter } from 'next/navigation';
import '../lib/i18n'; 

// Flexible schema matching fields coming from resident/worker submissions
interface Request {
  id: string;
  ward?: string;
  location?: string;
  type?: 'ondemand' | 'scheduled' | string;
  amount?: number;
  weight?: number;
  status?: 'pending' | 'assigned' | 'completed' | string;
  userId?: string;
  userEmail?: string;
}

export default function AuthorityDashboard() {
  const { t, i18n } = useTranslation();
  const [requests, setRequests] = useState<Request[]>([]);
  const [loading, setLoading] = useState(true);
  const router = useRouter();

  // Real-time listener streaming directly from the unified collection
  useEffect(() => {
    const requestsCollection = collection(db, 'pickup_requests');
    
    const unsubscribe = onSnapshot(requestsCollection, (snapshot) => {
      const items: Request[] = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...(doc.data() as Omit<Request, 'id'>),
      }));
      setRequests(items);
      setLoading(false);
    }, (error) => {
      console.error("Firestore live sync tracking failed:", error);
      setLoading(false);
    });

    return () => unsubscribe();
  }, []);

  // Update logic to sync action updates back into Firestore
  const updateStatus = async (id: string, nextStatus: string) => {
    try {
      const docRef = doc(db, 'pickup_requests', id);
      await updateDoc(docRef, { status: nextStatus });
    } catch (err) {
      console.error("Failed to sync structural phase transition:", err);
    }
  };

  const handleLogout = async () => {
    await signOut(auth);
    router.push('/');
  };

  if (loading) {
    return <div style={styles.centerContainer}>Syncing live network arrays...</div>;
  }

  return (
    <div style={styles.dashboardLayout}>
      {/* Upper Control Navigation Bar */}
      <nav style={styles.navbar}>
        <div>
          <h2 style={{ margin: 0, fontSize: '20px', color: '#172b4d' }}>WasteWise Authority</h2>
          <span style={{ fontSize: '12px', color: '#6b778c' }}>Control Management Panel</span>
        </div>
        <button onClick={handleLogout} style={styles.logoutBtn}>
          Logout
        </button>
      </nav>

      {/* Synchronized Live Request Monitoring Feed */}
      <div style={styles.mainContent}>
        <h3 style={{ color: '#172b4d', marginBottom: '20px' }}>Active Pickup Inbound Queue</h3>
        
        {requests.length === 0 ? (
          <p style={{ color: '#6b778c' }}>No incoming resident requests currently logged.</p>
        ) : (
          <div style={styles.tableResponsive}>
            <table style={styles.table}>
              <thead>
                <tr style={styles.thRow}>
                  <th style={styles.th}>Source ID / Location</th>
                  <th style={styles.th}>Collection Type</th>
                  <th style={styles.th}>Estimated Load</th>
                  <th style={styles.th}>Current Status</th>
                  <th style={styles.th}>Operations</th>
                </tr>
              </thead>
              <tbody>
                {requests.map((req) => {
                  // Fallbacks to handle varied formatting from resident/worker submissions smoothly
                  const locationDisplay = req.ward ? `Ward ${req.ward}` : (req.location || 'Unknown Area');
                  const requestType = req.type || 'ondemand';
                  const cargoAmount = req.amount ?? req.weight ?? 'N/A';
                  const lifecycleStatus = req.status || 'pending';

                  return (
                    <tr key={req.id} style={styles.tr}>
                      <td style={styles.td}>
                        <div style={{ fontWeight: '600', color: '#172b4d' }}>{locationDisplay}</div>
                        <div style={{ fontSize: '11px', color: '#6b778c' }}>ID: {req.id.slice(0, 8)}...</div>
                      </td>
                      <td style={styles.td}>
                        <span style={requestType.toLowerCase() === 'ondemand' ? styles.badgeOndemand : styles.badgeScheduled}>
                          {requestType.toUpperCase()}
                        </span>
                      </td>
                      <td style={styles.td}>{cargoAmount} {typeof cargoAmount === 'number' ? 'KG' : ''}</td>
                      <td style={styles.td}>
                        <span style={styles.statusBadge[lifecycleStatus.toLowerCase()] || styles.statusBadge.pending}>
                          {lifecycleStatus.toUpperCase()}
                        </span>
                      </td>
                      <td style={styles.td}>
                        {lifecycleStatus === 'pending' && (
                          <button onClick={() => updateStatus(req.id, 'assigned')} style={styles.assignBtn}>
                            Assign Driver
                          </button>
                        )}
                        {lifecycleStatus === 'assigned' && (
                          <button onClick={() => updateStatus(req.id, 'completed')} style={styles.completeBtn}>
                            Mark Completed
                          </button>
                        )}
                        {lifecycleStatus === 'completed' && (
                          <span style={{ color: '#36b37e', fontSize: '13px', fontWeight: '600' }}>Closed</span>
                        )}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}

const styles: { [key: string]: any } = {
  dashboardLayout: { minHeight: '100vh', backgroundColor: '#f4f6f8', fontFamily: 'system-ui, -apple-system, sans-serif' },
  centerContainer: { display: 'flex', justifyContent: 'center', alignItems: 'center', minHeight: '100vh', fontSize: '18px', fontWeight: '600', color: '#172b4d' },
  navbar: { display: 'flex', justifyContent: 'space-between', alignItems: 'center', backgroundColor: '#ffffff', padding: '15px 30px', boxShadow: '0 2px 4px rgba(0,0,0,0.05)', borderBottom: '1px solid #e3e6ec' },
  logoutBtn: { backgroundColor: '#ff5630', color: '#fff', border: 'none', padding: '8px 16px', borderRadius: '6px', fontWeight: '600', cursor: 'pointer' },
  mainContent: { padding: '40px 30px', maxWidth: '1200px', margin: '0 auto' },
  tableResponsive: { backgroundColor: '#ffffff', borderRadius: '8px', boxShadow: '0 4px 12px rgba(0,0,0,0.05)', overflow: 'hidden', border: '1px solid #e3e6ec' },
  table: { width: '100%', borderCollapse: 'collapse', textAlign: 'left' },
  thRow: { backgroundColor: '#f8f9fa', borderBottom: '2px solid #e3e6ec' },
  th: { padding: '15px 20px', fontSize: '14px', fontWeight: '600', color: '#4c5e7d' },
  tr: { borderBottom: '1px solid #f0f2f5' },
  td: { padding: '15px 20px', fontSize: '14px', color: '#172b4d' },
  badgeOndemand: { backgroundColor: '#deebff', color: '#0747a6', padding: '4px 8px', borderRadius: '4px', fontSize: '12px', fontWeight: '600' },
  badgeScheduled: { backgroundColor: '#eae6ff', color: '#403294', padding: '4px 8px', borderRadius: '4px', fontSize: '12px', fontWeight: '600' },
  assignBtn: { backgroundColor: '#0052cc', color: '#fff', border: 'none', padding: '6px 12px', borderRadius: '4px', cursor: 'pointer', fontSize: '13px', fontWeight: '600' },
  completeBtn: { backgroundColor: '#36b37e', color: '#fff', border: 'none', padding: '6px 12px', borderRadius: '4px', cursor: 'pointer', fontSize: '13px', fontWeight: '600' },
  statusBadge: {
    pending: { backgroundColor: '#ffebe6', color: '#bf2600', padding: '4px 8px', borderRadius: '4px', fontSize: '12px', fontWeight: '600' },
    assigned: { backgroundColor: '#fff0b3', color: '#172b4d', padding: '4px 8px', borderRadius: '4px', fontSize: '12px', fontWeight: '600' },
    completed: { backgroundColor: '#e3fcef', color: '#006644', padding: '4px 8px', borderRadius: '4px', fontSize: '12px', fontWeight: '600' }
  }
};