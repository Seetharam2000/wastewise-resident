import i18n from 'i18next';
import { initReactI18next } from 'react-i18next';

const resources = {
  en: {
    translation: {
      title: "WasteWise Admin Dashboard",
      subTitle: "Please login to manage pickup requests",
      emailLabel: "Email Address",
      passwordLabel: "Password",
      emailPlaceholder: "Enter your email",
      passwordPlaceholder: "Enter your password",
      buttonText: "Login",
      footerText: "Secure Admin Access Portal",
      toggleLang: "മലയാളത്തിലേക്ക് മാറ്റുക (Malayalam)"
    }
  },
  ml: {
    translation: {
      title: "വേസ്റ്റ്വൈസ് അഡ്മിൻ ഡാഷ്‌ബോർഡ്",
      subTitle: "പിക്കപ്പ് അഭ്യർത്ഥനകൾ നിയന്ത്രിക്കാൻ ലോഗിൻ ചെയ്യുക",
      emailLabel: "ഇമെയിൽ വിലാസം",
      passwordLabel: "പാസ്‌വേഡ്",
      emailPlaceholder: "ഇമെയിൽ നൽകുക",
      passwordPlaceholder: "പാസ്‌വേഡ് നൽകുക",
      buttonText: "ലോഗിൻ ചെയ്യുക",
      footerText: "സുരക്ഷിത അഡ്മിൻ ആക്സസ് പോർട്ടൽ",
      toggleLang: "Change to English"
    }
  }
};

i18n
  .use(initReactI18next)
  .init({
    resources,
    lng: 'en', // default language
    fallbackLng: 'en',
    interpolation: {
      escapeValue: false
    }
  });

export default i18n;