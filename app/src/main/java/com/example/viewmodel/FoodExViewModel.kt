package com.example.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.data.SampleDataProvider
import com.example.firebase.FirebaseManager
import com.example.model.*
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import java.util.UUID

sealed class Screen {
    object Home : Screen()
    data class RestaurantDetail(val restaurantId: String) : Screen()
    object Cart : Screen()
    data class OrderTracking(val orderId: String) : Screen()
    object Profile : Screen()
    object OrderHistory : Screen()
}

class FoodExViewModel : ViewModel() {

    private val firebaseManager = FirebaseManager()

    private val _currentScreen = MutableStateFlow<Screen>(Screen.Home)
    val currentScreen: StateFlow<Screen> = _currentScreen.asStateFlow()

    private val _searchQuery = MutableStateFlow("")
    val searchQuery: StateFlow<String> = _searchQuery.asStateFlow()

    private val _selectedFilter = MutableStateFlow("All") // "All", "Rating 4.5+", "Pure Veg", "Fast Delivery", "Great Offers"
    val selectedFilter: StateFlow<String> = _selectedFilter.asStateFlow()

    private val _userProfile = MutableStateFlow(
        UserProfile(
            uid = "user_guest",
            name = "Foodie Explorer",
            email = "foodie@foodex.com",
            phone = "+91 98765 43210",
            defaultAddress = "Flat 402, Lotus Towers, 100ft Road, Indiranagar, Bengaluru"
        )
    )
    val userProfile: StateFlow<UserProfile> = _userProfile.asStateFlow()

    private val _cartItems = MutableStateFlow<List<CartItem>>(emptyList())
    val cartItems: StateFlow<List<CartItem>> = _cartItems.asStateFlow()

    private val _orders = MutableStateFlow<List<Order>>(emptyList())
    val orders: StateFlow<List<Order>> = _orders.asStateFlow()

    private val _activeOrder = MutableStateFlow<Order?>(null)
    val activeOrder: StateFlow<Order?> = _activeOrder.asStateFlow()

    private val _isSignedInWithGoogle = MutableStateFlow(false)
    val isSignedInWithGoogle: StateFlow<Boolean> = _isSignedInWithGoogle.asStateFlow()

    init {
        // Initialize Firebase anonymous auth
        viewModelScope.launch {
            val user = firebaseManager.signInAnonymously()
            if (user != null) {
                _userProfile.value = _userProfile.value.copy(uid = user.uid)
                firebaseManager.saveUserProfile(_userProfile.value)
            }
        }
    }

    fun navigateTo(screen: Screen) {
        _currentScreen.value = screen
    }

    fun onSearchQueryChanged(query: String) {
        _searchQuery.value = query
    }

    fun onFilterSelected(filter: String) {
        _selectedFilter.value = if (_selectedFilter.value == filter) "All" else filter
    }

    fun getFilteredRestaurants(): List<Restaurant> {
        val query = _searchQuery.value.trim().lowercase()
        val filter = _selectedFilter.value

        return SampleDataProvider.restaurants.filter { rest ->
            val matchesQuery = query.isEmpty() ||
                    rest.name.lowercase().contains(query) ||
                    rest.cuisines.any { it.lowercase().contains(query) } ||
                    rest.location.lowercase().contains(query)

            val matchesFilter = when (filter) {
                "Rating 4.5+" -> rest.rating >= 4.5
                "Pure Veg" -> rest.isVegOnly
                "Fast Delivery" -> rest.deliveryTimeMins <= 25
                "Great Offers" -> rest.discountOffer != null
                else -> true
            }

            matchesQuery && matchesFilter
        }
    }

    fun addToCart(menuItem: MenuItem, restaurantId: String, restaurantName: String) {
        val currentList = _cartItems.value.toMutableList()
        // Check if item is from another restaurant -> clear old cart for single-restaurant delivery
        if (currentList.isNotEmpty() && currentList.first().restaurantId != restaurantId) {
            currentList.clear()
        }

        val existingIndex = currentList.indexOfFirst { it.menuItem.id == menuItem.id }
        if (existingIndex >= 0) {
            val existing = currentList[existingIndex]
            currentList[existingIndex] = existing.copy(quantity = existing.quantity + 1)
        } else {
            currentList.add(
                CartItem(
                    menuItem = menuItem,
                    restaurantId = restaurantId,
                    restaurantName = restaurantName,
                    quantity = 1
                )
            )
        }
        _cartItems.value = currentList
    }

    fun removeFromCart(menuItemId: String) {
        val currentList = _cartItems.value.toMutableList()
        val existingIndex = currentList.indexOfFirst { it.menuItem.id == menuItemId }
        if (existingIndex >= 0) {
            val existing = currentList[existingIndex]
            if (existing.quantity > 1) {
                currentList[existingIndex] = existing.copy(quantity = existing.quantity - 1)
            } else {
                currentList.removeAt(existingIndex)
            }
            _cartItems.value = currentList
        }
    }

    fun getItemQuantityInCart(itemId: String): Int {
        return _cartItems.value.find { it.menuItem.id == itemId }?.quantity ?: 0
    }

    fun getCartTotal(): Double {
        return _cartItems.value.sumOf { it.menuItem.price * it.quantity }
    }

    fun placeOrder(address: String, tip: Double = 20.0) {
        val cart = _cartItems.value
        if (cart.isEmpty()) return

        val itemTotal = getCartTotal()
        val deliveryFee = if (itemTotal > 500) 0.0 else 35.0
        val platformFee = 7.0
        val taxes = itemTotal * 0.05
        val discount = if (itemTotal >= 400) 50.0 else 0.0
        val grandTotal = itemTotal + deliveryFee + platformFee + taxes + tip - discount

        val firstItem = cart.first()
        val rest = SampleDataProvider.restaurants.find { it.id == firstItem.restaurantId }

        val newOrder = Order(
            id = "ORD-" + UUID.randomUUID().toString().substring(0, 8).uppercase(),
            userId = _userProfile.value.uid,
            restaurantId = firstItem.restaurantId,
            restaurantName = firstItem.restaurantName,
            restaurantImage = rest?.imageUrl ?: "",
            items = cart.map {
                OrderItemSummary(
                    itemId = it.menuItem.id,
                    name = it.menuItem.name,
                    price = it.menuItem.price,
                    quantity = it.quantity,
                    isVeg = it.menuItem.isVeg
                )
            },
            itemTotal = itemTotal,
            deliveryFee = deliveryFee,
            platformFee = platformFee,
            taxes = taxes,
            discount = discount,
            grandTotal = grandTotal,
            deliveryAddress = address,
            status = OrderStatus.PLACED,
            deliveryOtp = ((1000..9999).random()).toString(),
            riderName = "Rajesh Kumar",
            riderPhone = "+91 98450 12345",
            riderVehicle = "EV Ather 450X (KA 01 EK 7789)",
            timestamp = System.currentTimeMillis()
        )

        val updatedOrders = listOf(newOrder) + _orders.value
        _orders.value = updatedOrders
        _activeOrder.value = newOrder
        _cartItems.value = emptyList()

        // Persist to Firebase Firestore
        viewModelScope.launch {
            firebaseManager.saveOrder(newOrder)
        }

        // Navigate to Order Tracking screen
        _currentScreen.value = Screen.OrderTracking(newOrder.id)

        // Simulate live tracking order updates
        simulateLiveOrderProgress(newOrder.id)
    }

    private fun simulateLiveOrderProgress(orderId: String) {
        viewModelScope.launch {
            val stages = listOf(
                OrderStatus.CONFIRMED to 5000L,
                OrderStatus.COOKING to 7000L,
                OrderStatus.RIDER_ASSIGNED to 6000L,
                OrderStatus.OUT_FOR_DELIVERY to 8000L,
                OrderStatus.DELIVERED to 9000L
            )

            for ((status, delayTime) in stages) {
                delay(delayTime)
                val current = _activeOrder.value
                if (current != null && current.id == orderId) {
                    val updated = current.copy(status = status)
                    _activeOrder.value = updated
                    _orders.value = _orders.value.map { if (it.id == orderId) updated else it }
                    firebaseManager.saveOrder(updated)
                }
            }
        }
    }

    fun signInWithGoogle(name: String, email: String, photoUrl: String = "") {
        _isSignedInWithGoogle.value = true
        val updated = _userProfile.value.copy(
            name = name,
            email = email,
            photoUrl = photoUrl
        )
        _userProfile.value = updated
        viewModelScope.launch {
            firebaseManager.saveUserProfile(updated)
        }
    }

    fun updateDeliveryAddress(newAddress: String) {
        val updated = _userProfile.value.copy(defaultAddress = newAddress)
        _userProfile.value = updated
        viewModelScope.launch {
            firebaseManager.saveUserProfile(updated)
        }
    }

    fun signOut() {
        firebaseManager.signOut()
        _isSignedInWithGoogle.value = false
        _userProfile.value = UserProfile(
            uid = "user_guest",
            name = "Guest User",
            email = "guest@foodex.com",
            phone = "+91 98765 43210",
            defaultAddress = "Indiranagar, Bengaluru"
        )
    }
}
