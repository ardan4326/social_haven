/**
 * Migrate MySQL data to Firestore
 *
 * Prerequisites:
 *   1. npm install firebase-admin
 *   2. Download service account key from Firebase Console:
 *      Project Settings > Service accounts > Generate new private key
 *      Save as: scripts/serviceAccountKey.json
 *   3. Run the PHP export first:
 *      cd C:\xampp\htdocs\backend && php export_mysql.php
 *      Then copy C:\xampp\htdocs\backend\export\sportmate_db.json to scripts/
 *
 * Usage: node scripts/import_firestore.js
 */

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

// ── Config ──────────────────────────────────────────────────────────
const SERVICE_ACCOUNT_PATH = path.join(__dirname, 'serviceAccountKey.json');
const DATA_PATH = path.join(__dirname, 'sportmate_db.json');
// Default password for all migrated users (MUST be changed on first login)
const DEFAULT_PASSWORD = 'SportMate2024!';
// ────────────────────────────────────────────────────────────────────

// Validate files
if (!fs.existsSync(SERVICE_ACCOUNT_PATH)) {
  console.error('❌ serviceAccountKey.json not found. Download it from Firebase Console.');
  console.error('   Project Settings > Service accounts > Generate new private key');
  process.exit(1);
}
if (!fs.existsSync(DATA_PATH)) {
  console.error('❌ sportmate_db.json not found. Run the PHP export script first.');
  process.exit(1);
}

// Initialize Firebase Admin
const serviceAccount = require(SERVICE_ACCOUNT_PATH);
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();
db.settings({ ignoreUndefinedProperties: true });

const auth = admin.auth();

// Load exported data
const data = JSON.parse(fs.readFileSync(DATA_PATH, 'utf-8'));

const users = data.users || [];
const events = data.events || [];
const eventParticipants = data.event_participants || [];
const friends = data.friends || [];
const friendRequests = data.friend_requests || [];
const chats = data.chats || [];
const messages = data.messages || [];
const places = data.sports_places || [];
const partnerPosts = data.partner_posts || [];
const notifications = data.notifications || [];
const rememberTokens = data.remember_tokens || [];

// Track results
const stats = {
  usersCreated: 0,
  usersSkipped: 0,
  eventsImported: 0,
  participantsImported: 0,
  friendsImported: 0,
  friendRequestsImported: 0,
  chatsImported: 0,
  messagesImported: 0,
  placesImported: 0,
  partnerPostsImported: 0,
  notificationsImported: 0,
  errors: [],
};

// MySQL ID → Firestore document ID helper
function userId(mysqlId) {
  return `user_${mysqlId}`;
}
function eventId(mysqlId) {
  return `event_${mysqlId}`;
}
function chatId(mysqlId) {
  return `chat_${mysqlId}`;
}

function logError(context, error) {
  const msg = `[${context}] ${error.message || error}`;
  console.error(`  ❌ ${msg}`);
  stats.errors.push(msg);
}

async function migrateUsers() {
  console.log(`\n📦 Migrating ${users.length} users...`);

  for (const user of users) {
    const uid = userId(user.id);
    try {
      // Check if user already exists in Firebase Auth
      try {
        await auth.getUser(uid);
        console.log(`  ⏭️  User ${user.email} (${uid}) already exists, skipping`);
        stats.usersSkipped++;
        continue;
      } catch (e) {
        // User doesn't exist, create them
      }

      const userData = {
        uid,
        email: user.email || `${user.username || user.id}@migrated.local`,
        password: DEFAULT_PASSWORD,
        displayName: user.name || user.username || '',
        emailVerified: true,
        disabled: false,
      };

      const userRecord = await auth.createUser(userData);
      stats.usersCreated++;
      console.log(`  ✅ Created user ${user.email} → ${uid}`);
    } catch (error) {
      logError(`users/${user.email}`, error);
      continue;
    }

    // Write user profile to Firestore
    try {
      const profile = {
        uid,
        name: user.name || '',
        username: user.username || '',
        email: user.email || '',
        whatsapp: user.whatsapp || '',
        gender: user.gender || '',
        city: user.city || '',
        photo: user.photo || 'default.jpg',
        favorite_sport: user.favorite_sport || '',
        status: user.status || 'offline',
        last_seen: user.last_seen || null,
        created_at: user.created_at || null,
        friend_count: parseInt(user.friend_count) || 0,
        event_count: parseInt(user.event_count) || 0,
        isMigrated: true,
      };

      // Clean undefined/null values
      Object.keys(profile).forEach(k => {
        if (profile[k] === undefined || profile[k] === null) {
          delete profile[k];
        }
      });

      await db.collection('users').doc(uid).set(profile);
    } catch (error) {
      logError(`users/${uid}/firestore`, error);
    }
  }
}

async function migrateEvents() {
  console.log(`\n📦 Migrating ${events.length} events...`);

  for (const event of events) {
    try {
      const docId = eventId(event.id);
      const eventData = {
        title: event.title || '',
        sport_type: event.sport_type || '',
        image: event.image || 'default_event.jpg',
        location: event.location || '',
        latitude: event.latitude || null,
        longitude: event.longitude || null,
        event_date: event.event_date || '',
        event_time: event.event_time || '',
        description: event.description || '',
        max_participants: parseInt(event.max_participants) || 10,
        booking_price: parseFloat(event.booking_price) || 0,
        status: event.status || 'open',
        creator_id: userId(event.creator_id),
        created_at: event.created_at || null,
      };

      Object.keys(eventData).forEach(k => {
        if (eventData[k] === undefined || eventData[k] === null) {
          delete eventData[k];
        }
      });

      await db.collection('events').doc(docId).set(eventData);
      stats.eventsImported++;
    } catch (error) {
      logError(`events/${event.id}`, error);
    }
  }
}

async function migrateEventParticipants() {
  console.log(`\n📦 Migrating ${eventParticipants.length} event participants...`);

  for (const ep of eventParticipants) {
    try {
      const docId = `participant_${ep.id}`;
      const data = {
        event_id: eventId(ep.event_id),
        user_id: userId(ep.user_id),
        name: ep.name || '',
        whatsapp: ep.whatsapp || '',
        created_at: ep.created_at || null,
      };

      Object.keys(data).forEach(k => {
        if (data[k] === undefined || data[k] === null) delete data[k];
      });

      await db.collection('event_participants').doc(docId).set(data);
      stats.participantsImported++;
    } catch (error) {
      logError(`event_participants/${ep.id}`, error);
    }
  }
}

async function migrateFriends() {
  console.log(`\n📦 Migrating ${friends.length} friends...`);

  for (const f of friends) {
    try {
      const docId = `friend_${f.id}`;
      const data = {
        user_id: userId(f.user_id),
        friend_id: userId(f.friend_id),
        created_at: f.created_at || null,
      };

      Object.keys(data).forEach(k => {
        if (data[k] === undefined || data[k] === null) delete data[k];
      });

      await db.collection('friends').doc(docId).set(data);
      stats.friendsImported++;
    } catch (error) {
      logError(`friends/${f.id}`, error);
    }
  }
}

async function migrateFriendRequests() {
  console.log(`\n📦 Migrating ${friendRequests.length} friend requests...`);

  for (const fr of friendRequests) {
    try {
      const docId = `request_${fr.id}`;
      const data = {
        sender_id: userId(fr.sender_id),
        receiver_id: userId(fr.receiver_id),
        status: fr.status || 'pending',
        created_at: fr.created_at || null,
        updated_at: fr.updated_at || null,
      };

      Object.keys(data).forEach(k => {
        if (data[k] === undefined || data[k] === null) delete data[k];
      });

      await db.collection('friend_requests').doc(docId).set(data);
      stats.friendRequestsImported++;
    } catch (error) {
      logError(`friend_requests/${fr.id}`, error);
    }
  }
}

async function migrateChats() {
  console.log(`\n📦 Migrating ${chats.length} chats...`);

  for (const chat of chats) {
    try {
      const docId = chatId(chat.id);
      const data = {
        user1_id: userId(chat.user1_id),
        user2_id: userId(chat.user2_id),
        last_message: chat.last_message || '',
        last_time: chat.last_time || null,
        created_at: chat.created_at || null,
      };

      Object.keys(data).forEach(k => {
        if (data[k] === undefined || data[k] === null) delete data[k];
      });

      await db.collection('chats').doc(docId).set(data);
      stats.chatsImported++;
    } catch (error) {
      logError(`chats/${chat.id}`, error);
    }
  }
}

async function migrateMessages() {
  console.log(`\n📦 Migrating ${messages.length} messages...`);

  for (const msg of messages) {
    try {
      const docId = `msg_${msg.id}`;
      const data = {
        chat_id: chatId(msg.chat_id),
        sender_id: userId(msg.sender_id),
        receiver_id: userId(msg.receiver_id),
        text: msg.text || '',
        image: msg.image || null,
        is_read: parseInt(msg.is_read) || 0,
        timestamp: msg.timestamp || null,
      };

      Object.keys(data).forEach(k => {
        if (data[k] === undefined || data[k] === null) delete data[k];
      });

      await db.collection('messages').doc(docId).set(data);
      stats.messagesImported++;
    } catch (error) {
      logError(`messages/${msg.id}`, error);
    }
  }
}

async function migratePlaces() {
  console.log(`\n📦 Migrating ${places.length} sports places...`);

  for (const place of places) {
    try {
      const docId = `place_${place.id}`;
      const data = {
        user_id: userId(place.user_id),
        name: place.name || '',
        sport_type: place.sport_type || '',
        image: place.image || null,
        address: place.address || '',
        latitude: place.latitude || null,
        longitude: place.longitude || null,
        booking_price: place.booking_price != null ? parseFloat(place.booking_price) : null,
        description: place.description || '',
        created_at: place.created_at || null,
      };

      Object.keys(data).forEach(k => {
        if (data[k] === undefined || data[k] === null) delete data[k];
      });

      await db.collection('sports_places').doc(docId).set(data);
      stats.placesImported++;
    } catch (error) {
      logError(`sports_places/${place.id}`, error);
    }
  }
}

async function migratePartnerPosts() {
  console.log(`\n📦 Migrating ${partnerPosts.length} partner posts...`);

  for (const post of partnerPosts) {
    try {
      const docId = `post_${post.id}`;
      const data = {
        user_id: userId(post.user_id),
        sport_type: post.sport_type || '',
        title: post.title || '',
        description: post.description || '',
        location: post.location || '',
        latitude: post.latitude || null,
        longitude: post.longitude || null,
        date: post.date || '',
        time: post.time || '',
        created_at: post.created_at || null,
      };

      Object.keys(data).forEach(k => {
        if (data[k] === undefined || data[k] === null) delete data[k];
      });

      await db.collection('partner_posts').doc(docId).set(data);
      stats.partnerPostsImported++;
    } catch (error) {
      logError(`partner_posts/${post.id}`, error);
    }
  }
}

async function migrateNotifications() {
  console.log(`\n📦 Migrating ${notifications.length} notifications...`);

  for (const notif of notifications) {
    try {
      const docId = `notif_${notif.id}`;
      const data = {
        user_id: userId(notif.user_id),
        sender_id: userId(notif.sender_id),
        type: notif.type || '',
        title: notif.title || '',
        body: notif.body || '',
        is_read: parseInt(notif.is_read) || 0,
        created_at: notif.created_at || null,
      };

      Object.keys(data).forEach(k => {
        if (data[k] === undefined || data[k] === null) delete data[k];
      });

      await db.collection('notifications').doc(docId).set(data);
      stats.notificationsImported++;
    } catch (error) {
      logError(`notifications/${notif.id}`, error);
    }
  }
}

async function main() {
  console.log('🚀 Starting MySQL → Firestore migration');
  console.log(`   Project: ${admin.instance_.options_.projectId}`);
  console.log(`   Users to migrate: ${users.length}`);
  console.log(`   Default password: ${DEFAULT_PASSWORD}`);
  console.log('─'.repeat(50));

  console.time('Total migration time');

  await migrateUsers();
  await migrateEvents();
  await migrateEventParticipants();
  await migrateFriends();
  await migrateFriendRequests();
  await migrateChats();
  await migrateMessages();
  await migratePlaces();
  await migratePartnerPosts();
  await migrateNotifications();

  console.log('\n' + '═'.repeat(50));
  console.log('📊 Migration Summary:');
  console.log(`   ✅ Firebase Auth users created: ${stats.usersCreated}`);
  console.log(`   ⏭️  Firebase Auth users skipped (already exist): ${stats.usersSkipped}`);
  console.log(`   📅 Events: ${stats.eventsImported}`);
  console.log(`   👥 Event participants: ${stats.participantsImported}`);
  console.log(`   🤝 Friends: ${stats.friendsImported}`);
  console.log(`   📨 Friend requests: ${stats.friendRequestsImported}`);
  console.log(`   💬 Chats: ${stats.chatsImported}`);
  console.log(`   📝 Messages: ${stats.messagesImported}`);
  console.log(`   🏟️  Sports places: ${stats.placesImported}`);
  console.log(`   📌 Partner posts: ${stats.partnerPostsImported}`);
  console.log(`   🔔 Notifications: ${stats.notificationsImported}`);

  if (stats.errors.length > 0) {
    console.log(`\n⚠️  ${stats.errors.length} errors occurred:`);
    stats.errors.forEach(e => console.log(`   ${e}`));
  }

  console.timeEnd('Total migration time');
  console.log('\n🎉 Migration complete!');
  console.log(`\n📝 Notes:`);
  console.log(`   - Migrated users have password: ${DEFAULT_PASSWORD}`);
  console.log(`   - Ask users to reset their password on first login`);
  console.log(`   - Firebase UID format: user_{MySQL_id} (e.g. user_42)`);
  console.log(`   - Upload files (user photos, event images) from uploads/ to Firebase Storage manually`);

  process.exit(0);
}

main().catch(err => {
  console.error('❌ Migration failed:', err);
  process.exit(1);
});
