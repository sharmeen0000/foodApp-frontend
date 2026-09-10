package com.example.model

data class UserProfile(
    val uid: String = "",
    val name: String = "",
    val email: String = "",
    val photoUrl: String = "",
    val phone: String = "+91 98765 43210",
    val defaultAddress: String = "221B Baker St, Tech Park, Indiranagar, Bengaluru"
)

data class Restaurant(
    val id: String,
    val name: String,
    val tagLine: String,
    val cuisines: List<String>,
    val rating: Double,
    val ratingCount: String,
    val deliveryTimeMins: Int,
    val distanceKm: Double,
    val costForTwo: Int,
    val imageUrl: String,
    val isPromoted: Boolean = false,
    val discountOffer: String? = null,
    val isVegOnly: Boolean = false,
    val location: String = "Indiranagar, Bengaluru"
)

data class MenuItem(
    val id: String,
    val restaurantId: String,
    val name: String,
    val description: String,
    val price: Double,
    val isVeg: Boolean,
    val isBestseller: Boolean = false,
    val rating: Double = 4.5,
    val votes: Int = 120,
    val category: String, // "Recommended", "Starters", "Main Course", "Beverages", "Desserts"
    val imageUrl: String
)

data class CartItem(
    val menuItem: MenuItem,
    val restaurantId: String,
    val restaurantName: String,
    val quantity: Int
)

enum class OrderStatus(val displayName: String, val description: String) {
    PLACED("Order Placed", "Your order has been received by the restaurant"),
    CONFIRMED("Order Accepted", "Kitchen is preparing your fresh meal"),
    COOKING("Kitchen Cooking", "Chef is putting the final garnishes"),
    RIDER_ASSIGNED("Delivery Partner Assigned", "Rajesh Kumar is arriving at restaurant"),
    OUT_FOR_DELIVERY("Out for Delivery", "Rider is speeding towards your doorstep"),
    DELIVERED("Delivered", "Enjoy your hot meal! Bon appétit")
}

data class Order(
    val id: String = "",
    val userId: String = "",
    val restaurantId: String = "",
    val restaurantName: String = "",
    val restaurantImage: String = "",
    val items: List<OrderItemSummary> = emptyList(),
    val itemTotal: Double = 0.0,
    val deliveryFee: Double = 35.0,
    val platformFee: Double = 7.0,
    val taxes: Double = 0.0,
    val discount: Double = 0.0,
    val grandTotal: Double = 0.0,
    val deliveryAddress: String = "",
    val status: OrderStatus = OrderStatus.PLACED,
    val deliveryOtp: String = "4821",
    val riderName: String = "Rajesh Kumar",
    val riderPhone: String = "+91 98450 12345",
    val riderVehicle: String = "EV Scooter (KA 01 EK 7789)",
    val timestamp: Long = System.currentTimeMillis()
)

data class OrderItemSummary(
    val itemId: String = "",
    val name: String = "",
    val price: Double = 0.0,
    val quantity: Int = 1,
    val isVeg: Boolean = true
)
