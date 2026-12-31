# 📥 How to Get Download Links for Your Staff

## One-Time Setup (5 minutes)

### 1. Create GitHub Account (Free)
- Go to https://github.com → Sign up
- Verify email

### 2. Create New Repository
- Click **"+"** (top right) → **"New repository"**
- Name: `taskflow-jewellery`
- **Public** (so staff can download without login) or **Private** (you'll need to invite staff)
- ✅ **Don't** check "Add README"
- Click **"Create repository"**

### 3. Upload Your Code
**Option A: GitHub Web Upload (Easiest - No command line)**
1. On your new repo page → **"uploading an existing file"**
2. Drag the **entire `task_manager_app` folder contents** (not the folder itself, but everything inside)
3. Wait for upload
4. Click **"Commit changes"**

**Option B: Command Line (If comfortable)**
```bash
cd task_manager_app
git init
git add .
git commit -m "TaskFlow app"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/taskflow-jewellery.git
git push -u origin main
```

---

## 🏗️ **Automatic Builds Happen Instantly**

Once code is on GitHub:
1. Go to your repo → **"Actions"** tab
2. You'll see **"Build All Platforms"** running automatically
3. Wait 5-10 minutes for all 4 platforms to build
4. Click the completed run → **"Artifacts"** section on right
5. Download: `android-apk`, `windows-installer`, `macos-dmg`, `web-build`

---

## 🚀 **Create Official Release (Best for Sharing)**

### When you want to share with staff:

1. **Go to your repo** → **"Releases"** (right side) → **"Create a new release"**
2. **Tag version**: `v1.0.0` (or `v1.0.1`, `v1.1.0`, etc.)
3. **Release title**: `TaskFlow v1.0.0 - Jewellery Team Task Manager`
4. **Description**: (auto-generated or write your own)
5. Click **"Publish release"**

### 🎉 **Magic Happens:**
GitHub Actions will:
- Build all platforms again
- Attach **direct download links** to the release
- Create a permanent page: `https://github.com/YOUR_USERNAME/taskflow-jewellery/releases/tag/v1.0.0`

---

## 📱 **What Your Father Shares in WhatsApp Group**

Copy-paste this message (replace `YOUR_USERNAME`):

---

```
📱 **TaskFlow v1.0.0 - Company Task Manager**

Download for your device:

🤖 **Android**: https://github.com/YOUR_USERNAME/taskflow-jewellery/releases/download/v1.0.0/app-arm64-v8a-release.apk
   (Most phones - try this first)
   
💻 **Windows**: https://github.com/YOUR_USERNAME/taskflow-jewellery/releases/download/v1.0.0/taskflow-windows.zip
   (Extract ZIP → Run taskflow.exe)

🍎 **Mac**: https://github.com/YOUR_USERNAME/taskflow-jewellery/releases/download/v1.0.0/taskflow-macos.dmg
   (Open DMG → Drag to Applications)

🌐 **Web App** (no install): https://YOUR_USERNAME.github.io/taskflow-jewellery/
   (Works on any browser)

---
Made by Prince | For Jewellery Sales Team
```

---

## 🔄 **Future Updates**

When you want to push updates:
1. Make changes to code
2. Push to GitHub (or re-upload files)
3. Create new release: `v1.0.1`, `v1.1.0`, etc.
4. New download links generated automatically
5. Share new links in group

---

## ⚡ **Quick Commands Cheat Sheet**

| Task | Command |
|------|---------|
| View build status | GitHub → Actions tab |
| Download latest build | Actions → Latest run → Artifacts |
| Create release | GitHub → Releases → Create new release |
| View all releases | GitHub → Releases |

---

## 🆘 **Troubleshooting**

**"Build failed"**
- Check Actions tab → Click failed run → Read error logs
- Usually fixed by: `flutter pub get` then rebuild

**"APK won't install on phone"**
- Enable: Settings → Security → "Install unknown apps" → Allow Chrome/WhatsApp
- Try the `arm64-v8a` APK (most modern phones)

**"Windows says 'Unrecognized app'"**
- Click "More info" → "Run anyway" (it's unsigned but safe)

**"Mac says 'Cannot be opened'"**
- Right-click app → "Open" → "Open" again
- Or: System Settings → Privacy & Security → "Open Anyway"

---

## 💡 **Pro Tip: Enable GitHub Pages for Web App**

1. Repo → **Settings** → **Pages** (left sidebar)
2. Source: **"GitHub Actions"**
3. The web build will auto-deploy to: `https://YOUR_USERNAME.github.io/taskflow-jewellery/`
4. Staff can use it **without installing anything** - just open in browser!

---

## 📞 **Need Help?**

- GitHub Actions logs show exactly what went wrong
- Most issues: wait 5 mins and re-run the workflow (Actions → Re-run all jobs)
- For private repo: Staff need GitHub accounts to download (make it Public for easy access)

---

**That's it!** Once set up, your father just creates a new release tag and shares the links. Zero technical knowledge needed for staff - just click and install! 🎯