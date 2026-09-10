package com.example.firebase

import android.util.Log
import com.example.model.Order
import com.example.model.UserProfile
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.auth.FirebaseUser
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Query
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.tasks.await

class FirebaseManager {
    private val auth: FirebaseAuth? by lazy {
        try {
            FirebaseAuth.getInstance()
        } catch (e: Exception) {
            Log.w("FirebaseManager", "FirebaseAuth init warning: ${e.message}")
            null
        }
    }

    private val firestore: FirebaseFirestore? by lazy {
        try {
            FirebaseFirestore.getInstance()
        } catch (e: Exception) {
            Log.w("FirebaseManager", "FirebaseFirestore init warning: ${e.message}")
            null
        }
    }

    fun getCurrentFirebaseUser(): FirebaseUser? = auth?.currentUser

    suspend fun signInAnonymously(): FirebaseUser? {
        return try {
            val result = auth?.signInAnonymously()?.await()
            result?.user
        } catch (e: Exception) {
            Log.e("FirebaseManager", "Error signing in anonymously: ${e.message}")
            null
        }
    }

    suspend fun saveUserProfile(profile: UserProfile): Boolean {
        return try {
            val db = firestore ?: return false
            val uid = profile.uid.ifBlank { auth?.currentUser?.uid ?: "guest_user" }
            db.collection("users").document(uid).set(profile).await()
            true
        } catch (e: Exception) {
            Log.e("FirebaseManager", "Error saving user profile: ${e.message}")
            false
        }
    }

    suspend fun saveOrder(order: Order): Boolean {
        return try {
            val db = firestore ?: return false
            db.collection("orders").document(order.id).set(order).await()
            true
        } catch (e: Exception) {
            Log.e("FirebaseManager", "Error saving order: ${e.message}")
            false
        }
    }

    fun observeUserOrders(userId: String): Flow<List<Order>> = callbackFlow {
        val db = firestore
        if (db == null) {
            trySend(emptyList())
            close()
            return@callbackFlow
        }

        val listener = db.collection("orders")
            .whereEqualTo("userId", userId)
            .orderBy("timestamp", Query.Direction.DESCENDING)
            .addSnapshotListener { snapshot, error ->
                if (error != null) {
                    Log.w("FirebaseManager", "Listen failed.", error)
                    return@addSnapshotListener
                }
                if (snapshot != null) {
                    val orders = snapshot.toObjects(Order::class.java)
                    trySend(orders)
                }
            }

        awaitClose { listener.remove() }
    }

    fun signOut() {
        try {
            auth?.signOut()
        } catch (e: Exception) {
            Log.e("FirebaseManager", "Signout error: ${e.message}")
        }
    }
}
