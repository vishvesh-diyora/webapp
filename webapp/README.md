# webapp

Flutter app for designing websites from templates, saving them to **My Websites**, and exporting a static site you can host or run on your PC.

## Run the builder app on your PC

**Requirements:** [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable), with `flutter` on your PATH.

```bash
cd webapp
flutter pub get
flutter run
```

- **macOS / Windows desktop:** `flutter run -d macos` or `flutter run -d windows` (enable desktop if needed: `flutter config --enable-macos-desktop` / `--enable-windows-desktop`).
- **Chrome (web):** `flutter run -d chrome`.
- **VS Code / Cursor:** open the `webapp` folder and use the **webapp** launch configuration.

---

## Save button → download ZIP → run the site locally

When you tap **Save** on a template (category detail screen), the app:

1. Saves the site to **My Websites** in the app.
2. Builds a ZIP of your static site and saves it on disk.

### Where the ZIP is saved

| Platform | Location |
|----------|----------|
| **macOS** | `~/Downloads/<site-name>-website.zip` |
| **Windows** | `%USERPROFILE%\Downloads\<site-name>-website.zip` |
| **Linux** | `~/Downloads/<site-name>-website.zip` |

The snackbar after save shows the full file path when export succeeds.

### One-command local server (Mac)

After you have a ZIP from **Save** (in Downloads or anywhere):

```bash
cd /Users/vishvesh/Desktop/webapp/webapp
./tool/run_downloaded_template.sh ~/Downloads/your-site-website.zip
```

Then open **http://localhost:8080** (admin: **http://localhost:8080/admin**). Use **Ctrl+C** in that terminal to stop.

Demo sample (no Save needed):

```bash
flutter test test/export_sample_for_localhost_test.dart
./tool/run_downloaded_template.sh ~/Desktop/northline-sample-website.zip
```

### Run the downloaded site on your PC

1. **Unzip** the file (e.g. into `Desktop\my-site-website`).
2. Open a terminal **inside the unzipped folder** (the folder that contains `index.html` and `serve_local.py`).
3. Start the local server:

   **macOS / Linux:**
   ```bash
   python3 serve_local.py
   ```

   **Windows (Python 3 installed):**
   ```cmd
   python serve_local.py
   ```

   If Python is missing, install it from [python.org](https://www.python.org/downloads/) and try again.

4. Open a browser:
   - **Site:** `http://localhost:8080`
   - **Admin:** `http://localhost:8080/admin`

If port 8080 is busy, the script picks the next free port and prints the URL in the terminal.

> **Important:** Do **not** rely on double-clicking `index.html` or plain `python -m http.server` — `/admin` and client-side routes need the included `serve_local.py` (SPA fallback).

The ZIP also contains `README.txt` and `ADMIN_SETUP.md` for hosting, Firebase admin setup, and Cloudflare deploy.

### Business & Portfolio — `/admin` sections

After export, open `http://localhost:8080/admin` (or your hosted URL). For **Business profile** and **Portfolio** templates you can:

- **Section visibility** — turn each block on/off and change its title (services/skills, testimonials, offers, branches, awards, contact, footer).
- Edit list content: testimonials (name, review, stars), offers (badge + text), branches (name, address, location), awards (text + optional image).
- **Contact form** — customize the WhatsApp message template and button label (WhatsApp number is set under Profile).
- **Footer** — custom footer text instead of the default contact bar.

When a section is **off**, it does not appear on the public site.

---

## Developers — refresh the export viewer bundle

After changing the exported site UI, rebuild the bundle embedded in the app:

```bash
./tool/build_export_viewer.sh
```

## Resources

- [Flutter documentation](https://docs.flutter.dev/)
- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)