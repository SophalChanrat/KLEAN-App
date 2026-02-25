/**
 * User Preference Query Functions
 * 
 * CRUD operations for user preferences in Firestore
 */

const { db } = require("../utils/firestore");
const UserPreference = require("../models/UserPreference");

const COLLECTION = UserPreference.COLLECTION_NAME;

/**
 * Create or update user preferences
 * @param {string} userId - Firebase Auth UID
 * @param {Object} preferenceData - Preference data
 * @returns {Promise<Object>} Created/updated preference
 */
async function upsertUserPreference(userId, preferenceData) {
  const docRef = db.collection(COLLECTION).doc(userId);
  const doc = await docRef.get();
  
  const now = new Date();
  const data = {
    ...preferenceData,
    userId,
    updatedAt: now,
  };
  
  if (!doc.exists) {
    data.createdAt = now;
  }
  
  const preference = new UserPreference(data);
  preference.validate();
  
  await docRef.set(preference.toFirestore(), { merge: true });
  
  return preference.toFirestore();
}

/**
 * Get user preferences by user ID
 * @param {string} userId - Firebase Auth UID
 * @returns {Promise<Object|null>} User preferences or null
 */
async function getUserPreference(userId) {
  const doc = await db.collection(COLLECTION).doc(userId).get();
  
  if (!doc.exists) {
    return null;
  }
  
  return UserPreference.fromFirestore(doc).toFirestore();
}

/**
 * Delete user preferences
 * @param {string} userId - Firebase Auth UID
 * @returns {Promise<boolean>} Success status
 */
async function deleteUserPreference(userId) {
  await db.collection(COLLECTION).doc(userId).delete();
  return true;
}

/**
 * Update user location
 * @param {string} userId - Firebase Auth UID
 * @param {Object} location - { latitude, longitude, address }
 * @returns {Promise<Object>} Updated preference
 */
async function updateUserLocation(userId, location) {
  const docRef = db.collection(COLLECTION).doc(userId);
  
  await docRef.set({
    location,
    updatedAt: new Date(),
  }, { merge: true });
  
  const doc = await docRef.get();
  return UserPreference.fromFirestore(doc).toFirestore();
}

/**
 * Get users by preference criteria (for analytics/matching)
 * @param {Object} criteria - Filter criteria
 * @returns {Promise<Array>} Matching user preferences
 */
async function findUsersByPreferences(criteria) {
  let query = db.collection(COLLECTION);
  
  if (criteria.budgetTier) {
    query = query.where("budgetTier", "==", criteria.budgetTier);
  }
  
  if (criteria.preferredCuisine) {
    query = query.where("preferredCuisines", "array-contains", criteria.preferredCuisine);
  }
  
  if (criteria.preferredAmbience) {
    query = query.where("preferredAmbience", "array-contains", criteria.preferredAmbience);
  }
  
  const snapshot = await query.get();
  
  return snapshot.docs.map(doc => UserPreference.fromFirestore(doc).toFirestore());
}

module.exports = {
  upsertUserPreference,
  getUserPreference,
  deleteUserPreference,
  updateUserLocation,
  findUsersByPreferences,
};
