import { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import { registerAiConsentDialog } from "../lib/aiConsent";
import { S } from "./styles";

export default function AiConsentDialog() {
  const { t } = useTranslation();
  const [resolve, setResolve] = useState(null);
  useEffect(() => registerAiConsentDialog((done) => setResolve(() => done)), []);

  if (!resolve) return null;
  function answer(granted) {
    setResolve(null);
    resolve(granted);
  }
  return (
    <div style={{ ...S.modalOverlay, zIndex: 300 }} className="overlay-in" role="dialog" aria-modal="true" aria-labelledby="ai-consent-title">
      <div style={S.modal} className="sheet-in">
        <div style={S.modalHeader}><span id="ai-consent-title">{t("aiConsent.title")}</span></div>
        <p style={{ fontSize: 14, color: "var(--ink)", lineHeight: 1.8, margin: "0 0 10px" }}>{t("aiConsent.body")}</p>
        <p style={{ fontSize: 13, color: "var(--muted2)", lineHeight: 1.7, margin: "0 0 14px" }}>
          {t("aiConsent.google")} <a href="/privacy.html" target="_blank" rel="noopener noreferrer" style={{ color: "var(--gold)" }}>{t("privacy.link")}</a>
        </p>
        <button onClick={() => answer(true)} style={S.saveBtn}>{t("aiConsent.agree")}</button>
        <button onClick={() => answer(false)} style={{ ...S.exportBtn, marginTop: 10, marginBottom: 0 }}>{t("aiConsent.decline")}</button>
      </div>
    </div>
  );
}
