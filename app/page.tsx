'use client';
import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import './lib/i18n'; 
import { auth, db } from './lib/firebase'; // Single dot path because it's on the same folder level
import { signInWithEmailAndPassword, signOut } from 'firebase/auth';
import { doc, getDoc } from 'firebase/firestore';
import { useRouter } from 'next/navigation';

export default function AdminLogin() {
  const { t, i18n } = useTranslation();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [errorMessage, setErrorMessage] = useState('');
  const [loading, setLoading] = useState(false);
  const router = useRouter();

  const toggleLanguage = () => {
    const nextLanguage = i18n.language === 'en' ? 'ml' : 'en';
    i18n.changeLanguage(nextLanguage);
  };

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMessage('');
    setLoading(true);

    try {
      // 1. Log into Firebase Auth
      const userCredential = await signInWithEmailAndPassword(auth, email, password);
      const user = userCredential.user;

      if (user.email) {
        // 2. Look up authorization role document from Firestore collection
        const adminDocRef = doc(db, 'admins', user.email.toLowerCase());
        const adminSnapshot = await getDoc(adminDocRef);

        if (adminSnapshot.exists() && adminSnapshot.data().role === 'authority') {
          console.log("Authority role verified.");
          router.push('/dashboard'); // Route straight into your dashboard view folder
        } else {
          // Reject resident accounts immediately
          await signOut(auth);
          setErrorMessage(
            i18n.language === 'en' 
              ? "Access Denied. Resident accounts are not authorized to access this panel." 
              : "പ്രവേശനം നിഷേധിച്ചിരിക്കുന്നു. ഈ പാനൽ ഉപയോഗിക്കാൻ നിങ്ങൾക്ക് അനുമതിയില്ല."
          );
        }
      }
    } catch (error: any) {
      console.error("Auth error code:", error.code);
      if (error.code === 'auth/invalid-credential' || error.code === 'auth/wrong-password' || error.code === 'auth/user-not-found') {
        setErrorMessage(i18n.language === 'en' ? "Invalid email or password." : "തെറ്റായ ഇമെയിൽ അല്ലെങ്കിൽ പാസ്‌വേഡ്.");
      } else {
        setErrorMessage(i18n.language === 'en' ? "An error occurred. Please try again." : "ഒരു പിശക് സംഭവിച്ചു. വീണ്ടും ശ്രമിക്കുക.");
      }
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={styles.container}>
      <div style={styles.header}>
        <button 
          onClick={toggleLanguage} 
          style={styles.langButtonCompact}
          title={i18n.language === 'en' ? "Switch to Malayalam" : "Switch to English"}
        >
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" style={{ marginRight: '6px' }}>
            <circle cx="12" cy="12" r="10"></circle>
            <line x1="2" y1="12" x2="22" y2="12"></line>
            <path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"></path>
          </svg>
          <span style={{ fontWeight: '600' }}>
            {i18n.language === 'en' ? "ML" : "EN"}
          </span>
        </button>
      </div>

      <div style={styles.card}>
        <div style={styles.logoContainer}>
          <h1 style={styles.title}>WasteWise Admin Dashboard</h1>
          <p style={styles.subtitle}>Please login to manage pickup requests</p>
        </div>

        {errorMessage && (
          <div style={styles.errorAlert}>
            {errorMessage}
          </div>
        )}

        <form onSubmit={handleLogin} style={styles.form}>
          <div style={styles.inputGroup}>
            <label style={styles.label}>Email Address</label>
            <input 
              type="email" 
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="Enter your email"
              style={styles.input} 
              disabled={loading}
            />
          </div>

          <div style={styles.inputGroup}>
            <label style={styles.label}>Password</label>
            <input 
              type="password" 
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="Enter your password"
              style={styles.input} 
              disabled={loading}
            />
          </div>

          <button type="submit" style={styles.submitButton} disabled={loading}>
            {loading ? "Logging in..." : "Login"}
          </button>
        </form>

        <div style={styles.footer}>
          <p style={styles.footerText}>Secure Admin Access Portal</p>
        </div>
      </div>
    </div>
  );
}

const styles: { [key: string]: React.CSSProperties } = {
  container: { display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', minHeight: '100vh', backgroundColor: '#f4f6f8', fontFamily: 'system-ui, -apple-system, sans-serif', padding: '20px' },
  header: { width: '100%', maxWidth: '450px', display: 'flex', justifyContent: 'flex-end', marginBottom: '15px' },
  langButtonCompact: { display: 'flex', alignItems: 'center', backgroundColor: 'rgba(0, 0, 0, 0.06)', color: '#333333', border: '1px solid rgba(0, 0, 0, 0.1)', padding: '6px 12px', borderRadius: '20px', cursor: 'pointer', fontSize: '13px', boxShadow: '0 1px 2px rgba(0,0,0,0.05)' },
  card: { width: '100%', maxWidth: '450px', backgroundColor: '#ffffff', borderRadius: '12px', boxShadow: '0 4px 12px rgba(0,0,0,0.1)', padding: '40px 30px', boxSizing: 'border-box' },
  logoContainer: { textAlign: 'center', marginBottom: '30px' },
  title: { fontSize: '24px', color: '#172b4d', margin: '0 0 10px 0', fontWeight: '700', lineHeight: '1.3' },
  subtitle: { fontSize: '14px', color: '#6b778c', margin: 0 },
  errorAlert: { backgroundColor: '#ffebe6', color: '#bf2600', padding: '10px 14px', borderRadius: '6px', fontSize: '14px', fontWeight: '600', marginBottom: '20px', border: '1px solid #ffbdad', lineHeight: '1.4' },
  form: { display: 'flex', flexDirection: 'column' },
  inputGroup: { marginBottom: '20px', display: 'flex', flexDirection: 'column' },
  label: { fontSize: '14px', fontWeight: '600', color: '#4c5e7d', marginBottom: '8px' },
  input: { padding: '12px 16px', borderRadius: '6px', border: '1px solid #cccccc', fontSize: '15px', outline: 'none', color: '#333333' },
  submitButton: { backgroundColor: '#36b37e', color: '#ffffff', border: 'none', padding: '14px', borderRadius: '6px', fontSize: '16px', fontWeight: '600', cursor: 'pointer', marginTop: '10px', boxShadow: '0 2px 4px rgba(0,0,0,0.1)' },
  footer: { marginTop: '30px', textAlign: 'center', borderTop: '1px solid #f0f2f5', paddingTop: '20px' },
  footerText: { fontSize: '12px', color: '#97a0af', margin: 0 }
};