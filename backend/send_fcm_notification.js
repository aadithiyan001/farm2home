/**
 * FarmFlow - Server-Side FCM Notification Dispatcher (Node.js Reference)
 * 
 * SECURITY NOTICE:
 * Do NOT bundle this script or serviceAccountKey.json into your Flutter client app.
 * This runs securely on your Node.js backend server or Google Cloud Functions.
 * 
 * Requirements:
 * npm install firebase-admin
 * 
 * Usage:
 * node send_fcm_notification.js <FCM_DEVICE_TOKEN> [EVENT_TYPE]
 */

const admin = require('firebase-admin');

// 1. Initialize Firebase Admin SDK with Service Account
// Download your Service Account JSON from Firebase Console -> Project Settings -> Service Accounts
// Set GOOGLE_APPLICATION_CREDENTIALS environment variable or provide path here:
const serviceAccount = process.env.FIREBASE_SERVICE_ACCOUNT_KEY 
  ? JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_KEY)
  : require('./serviceAccountKey.json'); // Place your secure key in backend/

if (!admin.apps.length) {
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
  });
}

/**
 * Sends a real Android push notification to a farmer's device.
 * Uses FCM HTTP v1 API with high priority and FarmFlow notification channel.
 */
async function sendFarmFlowNotification(deviceToken, event) {
  const message = {
    token: deviceToken,
    notification: {
      title: event.title,
      body: event.body,
    },
    data: {
      route: event.route || 'slot_confirmed',
      bookingId: event.bookingId || '',
      centreName: event.centreName || '',
      timeSlot: event.timeSlot || '',
      lotId: event.lotId || '',
      transactionId: event.transactionId || '',
      click_action: 'FLUTTER_NOTIFICATION_CLICK',
    },
    android: {
      priority: 'high',
      notification: {
        channelId: 'farmflow_updates',
        icon: 'ic_launcher',
        color: '#1B5E20',
        sound: 'default',
        priority: 'high',
        clickAction: 'FLUTTER_NOTIFICATION_CLICK',
      },
    },
  };

  try {
    const response = await admin.messaging().send(message);
    console.log('[FarmFlow FCM Server] Successfully sent notification:', response);
    return response;
  } catch (error) {
    console.error('[FarmFlow FCM Server] Error sending notification:', error);
    throw error;
  }
}

// Example CLI trigger
const deviceToken = process.argv[2];
const eventType = process.argv[3] || 'slot_confirmed';

if (!deviceToken) {
  console.log('Usage: node send_fcm_notification.js <FCM_DEVICE_TOKEN> [slot_confirmed|quality_verified|payment_received]');
  process.exit(0);
}

const sampleEvents = {
  slot_confirmed: {
    title: 'Procurement Slot Confirmed',
    body: 'Your Tomato • 500 kg slot is confirmed at Erode Centre for 2:30 PM.',
    route: 'slot_confirmed',
    bookingId: 'BK-F2H-8420',
    centreName: 'Erode Central Regulated Hub',
    timeSlot: '2:30 PM',
  },
  quality_verified: {
    title: 'Produce Accepted — Grade A',
    body: 'Your Tomato lot (LOT-1709283) passed mandi quality inspection with Grade A.',
    route: 'procurement_tracking',
    lotId: 'LOT-1709283',
  },
  payment_received: {
    title: 'Payment Received',
    body: 'DBT bank transfer of ₹16,500 for Tomato (Ref: TXN-98421) credited to your account.',
    route: 'payment_received',
    transactionId: 'TXN-98421',
  },
};

const eventToSend = sampleEvents[eventType] || sampleEvents.slot_confirmed;
console.log(`[FarmFlow FCM Server] Dispatching ${eventType} to token: ${deviceToken}`);
sendFarmFlowNotification(deviceToken, eventToSend);
