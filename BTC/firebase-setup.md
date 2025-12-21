# Firebase Setup Guide for BTC Community App

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or "Add project"
3. Enter project name: `BTC-Community-App`
4. Enable Google Analytics: **Yes** (free, useful for insights)
5. Choose Analytics account: Create new or use existing
6. Click "Create project"

## Step 2: Add iOS App to Firebase

1. In Firebase Console, click "Add app" → **iOS**
2. Enter iOS bundle ID: `arprolland.BTC` (from your Xcode project)
3. Enter App nickname: "BTC Community App"
4. **Download** `GoogleService-Info.plist` file
5. **Keep this file** - we'll add it to Xcode

## Step 3: Enable Firebase Services

### Authentication
1. Go to **Authentication** → **Sign-in method**
2. Enable **Phone** provider
3. Add your phone number for testing

### Firestore Database
1. Go to **Firestore Database** → **Create database**
2. Choose **Start in test mode** (we'll secure it later)
3. Choose a location (closest to your users)

### Cloud Messaging
1. Go to **Cloud Messaging** (no additional setup needed)
2. This will be used for push notifications

## Step 4: Add GoogleService-Info.plist to Xcode

1. **Drag** the downloaded `GoogleService-Info.plist` file into your Xcode project
2. **Make sure** "Copy items if needed" is checked
3. **Make sure** "Add to target: BTC" is checked
4. Click "Finish"

## Step 5: Add Firebase Dependencies

1. In Xcode, go to **File** → **Add Package Dependencies**
2. Enter URL: `https://github.com/firebase/firebase-ios-sdk`
3. Click "Add Package"
4. Select these products:
   - **FirebaseAuth**
   - **FirebaseFirestore**
   - **FirebaseMessaging**
   - **FirebaseAnalytics**
5. Click "Add Package"

## Step 6: Configure Security Rules

1. Go to **Firestore Database** → **Rules**
2. Replace the default rules with the content from `firestore.rules` file
3. Click "Publish"

## Step 7: Add Admin Phone Numbers

1. Go to **Firestore Database** → **Data**
2. Create a new collection called `adminPhones`
3. Add documents with your admin phone numbers:
   - Document ID: `admin1`, `admin2`, etc.
   - Fields:
     - `phoneNumber`: `+1234567890` (your phone number)
     - `isActive`: `true`
     - `addedAt`: (current timestamp)

## Step 8: Test the Setup

1. Build and run your app
2. Check the Xcode console for Firebase connection messages
3. Try creating a post (should work if you're an admin)
4. Try submitting a maintenance request

## Troubleshooting

### Common Issues:

1. **"Firebase not configured" error**
   - Make sure `GoogleService-Info.plist` is in your Xcode project
   - Make sure it's added to the target

2. **"Permission denied" error**
   - Check that your phone number is in the `adminPhones` collection
   - Verify the security rules are published

3. **"No such module 'Firebase'" error**
   - Make sure Firebase packages are added to your project
   - Clean build folder (Product → Clean Build Folder)

4. **App crashes on launch**
   - Check that Firebase is initialized in `BTCApp.swift`
   - Verify all required packages are imported

## Next Steps

Once Firebase is set up:
1. Test all functionality
2. Add more admin phone numbers as needed
3. Configure push notifications
4. Set up production security rules
5. Deploy to App Store

## Cost Information

- **Firebase Free Tier**: 1GB storage, 50K reads/day, 20K writes/day
- **Typical Community App**: 100-500 users = well within free limits
- **Estimated Monthly Cost**: $0-5 for small communities
