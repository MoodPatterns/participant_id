# Participant Id

_Create secure, anonymous, and stable Participant IDs for academic research._

**Participant Id** is a free, open-source mobile application designed to support psychological, medical, and social science research while safeguarding study participants' privacy. It generates secure, anonymous, and reproducible participant identification codes directly on the user's device.

For more context on the motivation behind this project and a detailed discussion of the underlying design choices, please read the [Medium post](https://medium.com/@b.piskernik/participant-ids-taken-seriously-579a47afc87f).

> **Using Participant Id in your study?** Please let us know! We would love to feature your project on the [app's homepage](https://moodpatterns.info/participantId/index.html).

---

## ✨ Features & Privacy Principles

- **🔒 100% On-Device & Offline Privacy:** No data is stored or transmitted over the internet. Participants can even turn off network access while using the app.
- **🔄 Reproducible & Stable IDs:** Uses personal information with stable answers over time for adults. Participants do not need to memorize or store their ID—re-entering the answers generates the exact same ID every time.
- **🔑 Standard Cryptographic Hashing:** Utilizes industry-standard MD5 hashing to turn inputs into irreversible, unique alphanumeric IDs.
- **📱 Multiple Export Options:** Display participant IDs as standard alphanumeric hashes, BIP39 mnemonic phrases, or QR codes.
- **🌐 Multilingual Support:** Designed for international academic field studies.

---

## 🌍 Supported Languages & Localization

The app currently supports:
- 🇬🇧 **English (`en`)**
- 🇩🇪 **German (`de`)**
- 🇪🇸 **Spanish (`es`)**

### High-Priority Target Languages
To support academic researchers worldwide—especially across international field studies and regional ethics requirements (e.g., GDPR)—we are actively seeking community contributions for additional localizations:
- 🇫🇷 **French (`fr`)** *(France, Belgium, Switzerland, Canada, Francophone research hubs)*
- 🇳🇱 **Dutch (`nl`)** *(Netherlands & Flanders research institutions)*
- 🇨🇳 **Chinese (`zh-CN` / `zh-TW`)** *(East Asian research hubs)*
- 🇯🇵 **Japanese (`ja`)**
- 🇧🇷 **Portuguese (`pt` / `pt-BR`)** *(Latin American health and behavioral research)*
- 🇮🇹 **Italian (`it`)**

---

## 🤝 Contributing

Contributions are warmly welcomed to make the app more accessible, transparent, and lightweight.

### Adding a New Language / Translation
Localization contributions are especially appreciated! Adding a new language requires translating ~60 short strings:

1. **Tech-savvy contributors:** 
   - Fork the repository.
   - Create a new locale JSON file in `assets/translations/` (e.g., `es.json` based on [`en.json`](assets/translations/en.json)).
   - Submit a Pull Request.
2. **Non-technical contributors:** 
   - Create a JSON file structured like [`en.json`](assets/translations/en.json) or submit the translated key-value pairs via a [GitHub Issue](https://github.com/MoodPatterns/participant_id/issues).

### Non-Breaking Improvements
Contributions to refine UI/UX, enhance transparency, optimize lightweight performance, or add support for additional platforms (iOS, Web, Desktop) are welcome. Please open an issue to discuss your proposed change before submitting a Pull Request.

### Breaking Changes
> [!IMPORTANT]
> **Strict Policy on Hash Stability:** Pull Requests that break current hashing logic or alter existing questions will **not** be accepted, as doing so would invalidate existing participant IDs in active studies.
> If your research setup requires different questions or custom hashing algorithms, please fork the repository. If you are not tech-savvy and require custom adaptations, please reach out directly!
