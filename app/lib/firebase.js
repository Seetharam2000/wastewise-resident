import { initializeApp, getApps } from 'firebase/app';
import { getFirestore } from 'firebase/firestore';
import { getAuth } from 'firebase/auth'; // 1. Import the Auth module

const firebaseConfig = {
  apiKey: "AIzaSyAjHCP1kEdM5Uiohl2mmIltlgWZKLjfBQI",
  authDomain: "wastewise-prod.firebaseapp.com",
  projectId: "wastewise-prod",
  storageBucket: "wastewise-prod.firebasestorage.app",
  messagingSenderId: "448086424376",
  appId: "1:448086424376:web:df16585312bbb7aa431fcd"
};

const app = getApps().length === 0 ? initializeApp(firebaseConfig) : getApps()[0];

export const db = getFirestore(app);
export const auth = getAuth(app); // 2. Export the authenticated channel instance