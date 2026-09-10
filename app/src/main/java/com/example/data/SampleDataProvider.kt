package com.example.data

import com.example.model.MenuItem
import com.example.model.Restaurant

object SampleDataProvider {

    val restaurants = listOf(
        Restaurant(
            id = "rest_1",
            name = "Meghana Foods",
            tagLine = "Iconic Biryani & Andhra Delicacies",
            cuisines = listOf("Biryani", "Andhra", "North Indian", "Seafood"),
            rating = 4.6,
            ratingCount = "24K+ ratings",
            deliveryTimeMins = 28,
            distanceKm = 2.4,
            costForTwo = 650,
            imageUrl = "https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?auto=format&fit=crop&w=600&q=80",
            isPromoted = true,
            discountOffer = "50% OFF up to ₹100",
            isVegOnly = false,
            location = "Koramangala, Bengaluru"
        ),
        Restaurant(
            id = "rest_2",
            name = "Truffles American Diner",
            tagLine = "Gourmet Burgers, Steaks & Shakes",
            cuisines = listOf("Burgers", "American", "Pasta", "Desserts"),
            rating = 4.7,
            ratingCount = "38K+ ratings",
            deliveryTimeMins = 32,
            distanceKm = 3.1,
            costForTwo = 700,
            imageUrl = "https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=600&q=80",
            isPromoted = false,
            discountOffer = "Flat ₹125 OFF on ₹499",
            isVegOnly = false,
            location = "Indiranagar 100ft Rd"
        ),
        Restaurant(
            id = "rest_3",
            name = "Udupi Grand Heritage",
            tagLine = "Crispy Dosas, Filter Coffee & South Indian Thali",
            cuisines = listOf("South Indian", "Pure Veg", "Breakfast"),
            rating = 4.5,
            ratingCount = "15K+ ratings",
            deliveryTimeMins = 20,
            distanceKm = 1.2,
            costForTwo = 300,
            imageUrl = "https://images.unsplash.com/photo-1668236543090-82eba5ee5976?auto=format&fit=crop&w=600&q=80",
            isPromoted = false,
            discountOffer = "FREE Delivery over ₹199",
            isVegOnly = true,
            location = "CMH Road, Indiranagar"
        ),
        Restaurant(
            id = "rest_4",
            name = "Pizza Bella Artisanal",
            tagLine = "Woodfired Neapolitan Sourdough Pizzas",
            cuisines = listOf("Pizza", "Italian", "Garlic Breads"),
            rating = 4.4,
            ratingCount = "9K+ ratings",
            deliveryTimeMins = 35,
            distanceKm = 4.0,
            costForTwo = 850,
            imageUrl = "https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=600&q=80",
            isPromoted = true,
            discountOffer = "Buy 1 Get 1 on Large",
            isVegOnly = false,
            location = "HAL 2nd Stage"
        ),
        Restaurant(
            id = "rest_5",
            name = "The Fatty Bao Asian",
            tagLine = "Steamed Dimsums, Ramen Bowls & Sushi",
            cuisines = listOf("Asian", "Chinese", "Dimsums", "Sushi"),
            rating = 4.8,
            ratingCount = "12K+ ratings",
            deliveryTimeMins = 40,
            distanceKm = 4.8,
            costForTwo = 1100,
            imageUrl = "https://images.unsplash.com/photo-1569718212165-3a8278d5f624?auto=format&fit=crop&w=600&q=80",
            isPromoted = false,
            discountOffer = "20% OFF using FOODEX20",
            isVegOnly = false,
            location = "12th Main Indiranagar"
        ),
        Restaurant(
            id = "rest_6",
            name = "Keventers Milkshakes & Desserts",
            tagLine = "Thick Shakes, Sundaes & Hot Chocolates",
            cuisines = listOf("Beverages", "Desserts", "Ice Creams"),
            rating = 4.3,
            ratingCount = "7K+ ratings",
            deliveryTimeMins = 18,
            distanceKm = 1.5,
            costForTwo = 400,
            imageUrl = "https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=600&q=80",
            isPromoted = false,
            discountOffer = "Flat ₹50 OFF",
            isVegOnly = true,
            location = "Indiranagar Club Area"
        )
    )

    val menuItems = mapOf(
        "rest_1" to listOf(
            MenuItem(
                id = "m1_1",
                restaurantId = "rest_1",
                name = "Meghana Special Chicken Biryani",
                description = "Signature long grain basmati rice tossed with spiced boneless Andhra chicken fry and hardboiled egg.",
                price = 370.0,
                isVeg = false,
                isBestseller = true,
                rating = 4.8,
                votes = 4200,
                category = "Recommended",
                imageUrl = "https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m1_2",
                restaurantId = "rest_1",
                name = "Andhra Chilli Chicken Dry",
                description = "Fiery green chilli infused batter fried chicken cubes with curry leaves and garlic crisps.",
                price = 330.0,
                isVeg = false,
                isBestseller = true,
                rating = 4.7,
                votes = 2100,
                category = "Starters",
                imageUrl = "https://images.unsplash.com/photo-1610057099443-fde8c4d50f91?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m1_3",
                restaurantId = "rest_1",
                name = "Paneer 65 Biryani",
                description = "Fragrant rice layered with tender cottage cheese cubes tossed in spicy aromatic 65 masala.",
                price = 310.0,
                isVeg = true,
                isBestseller = false,
                rating = 4.4,
                votes = 890,
                category = "Main Course",
                imageUrl = "https://images.unsplash.com/photo-1645177628172-a94c1f96e6db?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m1_4",
                restaurantId = "rest_1",
                name = "Chicken Lollipop (6 pcs)",
                description = "Crispy French-trimmed chicken wingettes served with hot schezwan dip.",
                price = 320.0,
                isVeg = false,
                isBestseller = false,
                rating = 4.6,
                votes = 1150,
                category = "Starters",
                imageUrl = "https://images.unsplash.com/photo-1527477321055-436158a2b00d?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m1_5",
                restaurantId = "rest_1",
                name = "Fresh Sweet Lassi",
                description = "Chilled thick churned curd flavored with cardamom and saffron droplets.",
                price = 90.0,
                isVeg = true,
                isBestseller = false,
                rating = 4.5,
                votes = 430,
                category = "Beverages",
                imageUrl = "https://images.unsplash.com/photo-1550547660-d9450f859349?auto=format&fit=crop&w=400&q=80"
            )
        ),
        "rest_2" to listOf(
            MenuItem(
                id = "m2_1",
                restaurantId = "rest_2",
                name = "All American Cheese Burger",
                description = "Juicy grilled patty topped with double molten cheddar, gherkins, caramelized onions and secret relish.",
                price = 290.0,
                isVeg = false,
                isBestseller = true,
                rating = 4.9,
                votes = 5200,
                category = "Recommended",
                imageUrl = "https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m2_2",
                restaurantId = "rest_2",
                name = "Crispy Veg Sloppy Joe",
                description = "Crunchy spiced potato-pea patty layered with house coleslaw and herb garlic spread.",
                price = 220.0,
                isVeg = true,
                isBestseller = false,
                rating = 4.5,
                votes = 1320,
                category = "Main Course",
                imageUrl = "https://images.unsplash.com/photo-1550547660-d9450f859349?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m2_3",
                restaurantId = "rest_2",
                name = "Peri Peri Loaded French Fries",
                description = "Golden crisp skin-on potato fries dusted generously with spicy African peri peri seasoning.",
                price = 160.0,
                isVeg = true,
                isBestseller = true,
                rating = 4.7,
                votes = 3400,
                category = "Starters",
                imageUrl = "https://images.unsplash.com/photo-1576107232684-1279f3908594?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m2_4",
                restaurantId = "rest_2",
                name = "Ferrero Rocher Decadence Shake",
                description = "Rich chocolate hazelnut shake whipped with crunchy wafers and dark chocolate drizzle.",
                price = 240.0,
                isVeg = true,
                isBestseller = true,
                rating = 4.8,
                votes = 2900,
                category = "Beverages",
                imageUrl = "https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=400&q=80"
            )
        ),
        "rest_3" to listOf(
            MenuItem(
                id = "m3_1",
                restaurantId = "rest_3",
                name = "Special Ghee Roast Masala Dosa",
                description = "Golden crisp sourdough fermented crepe smeared with pure aromatic desi cow ghee and potato filling.",
                price = 140.0,
                isVeg = true,
                isBestseller = true,
                rating = 4.9,
                votes = 6700,
                category = "Recommended",
                imageUrl = "https://images.unsplash.com/photo-1668236543090-82eba5ee5976?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m3_2",
                restaurantId = "rest_3",
                name = "Steamed Button Idli (2 pcs) with Vada",
                description = "Pillow-soft rice cakes served with hot sambar and freshly ground coconut-coriander chutney.",
                price = 95.0,
                isVeg = true,
                isBestseller = true,
                rating = 4.7,
                votes = 4500,
                category = "Starters",
                imageUrl = "https://images.unsplash.com/photo-1589301760014-d929f3979dbc?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m3_3",
                restaurantId = "rest_3",
                name = "Authentic Degree Filter Kaapi",
                description = "Traditional freshly brewed chicory decoction blended with boiled frothy milk.",
                price = 45.0,
                isVeg = true,
                isBestseller = true,
                rating = 4.9,
                votes = 3800,
                category = "Beverages",
                imageUrl = "https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=400&q=80"
            )
        ),
        "rest_4" to listOf(
            MenuItem(
                id = "m4_1",
                restaurantId = "rest_4",
                name = "Classic Margherita Woodfired Pizza",
                description = "San Marzano tomato sauce, fresh buffalo mozzarella, virgin olive oil, and sweet Italian basil leaves.",
                price = 420.0,
                isVeg = true,
                isBestseller = true,
                rating = 4.8,
                votes = 1900,
                category = "Recommended",
                imageUrl = "https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m4_2",
                restaurantId = "rest_4",
                name = "Smoked BBQ Chicken & Jalapeno Pizza",
                description = "Slow smoked BBQ pulled chicken, fiery pickled jalapenos, bell peppers and smoked gouda cheese.",
                price = 540.0,
                isVeg = false,
                isBestseller = true,
                rating = 4.7,
                votes = 2300,
                category = "Main Course",
                imageUrl = "https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m4_3",
                restaurantId = "rest_4",
                name = "Stuffed Cheesy Garlic Bread",
                description = "Artisan baguette loaded with herbs, garlic butter, and oozing mozzarella strings.",
                price = 190.0,
                isVeg = true,
                isBestseller = false,
                rating = 4.5,
                votes = 980,
                category = "Starters",
                imageUrl = "https://images.unsplash.com/photo-1619535860434-ba1d8fa12536?auto=format&fit=crop&w=400&q=80"
            )
        ),
        "rest_5" to listOf(
            MenuItem(
                id = "m5_1",
                restaurantId = "rest_5",
                name = "Crystal Vegetable & Truffle Dimsums",
                description = "Translucent dumplings stuffed with water chestnut, exotic mushrooms and fragrant black truffle oil.",
                price = 380.0,
                isVeg = true,
                isBestseller = true,
                rating = 4.8,
                votes = 1540,
                category = "Recommended",
                imageUrl = "https://images.unsplash.com/photo-1569718212165-3a8278d5f624?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m5_2",
                restaurantId = "rest_5",
                name = "Spicy Chicken Katsu Ramen Bowl",
                description = "Rich 12-hour simmered chicken broth, springy ramen noodles, soft boiled ajitsuke egg, nori and crispy chicken cutlet.",
                price = 490.0,
                isVeg = false,
                isBestseller = true,
                rating = 4.9,
                votes = 2100,
                category = "Main Course",
                imageUrl = "https://images.unsplash.com/photo-1569718212165-3a8278d5f624?auto=format&fit=crop&w=400&q=80"
            )
        ),
        "rest_6" to listOf(
            MenuItem(
                id = "m6_1",
                restaurantId = "rest_6",
                name = "Original Belgian Chocolate Shake",
                description = "Thick, creamy milkshake made from pure Belgian dark cocoa beans.",
                price = 220.0,
                isVeg = true,
                isBestseller = true,
                rating = 4.8,
                votes = 3200,
                category = "Recommended",
                imageUrl = "https://images.unsplash.com/photo-1572490122747-3968b75cc699?auto=format&fit=crop&w=400&q=80"
            ),
            MenuItem(
                id = "m6_2",
                restaurantId = "rest_6",
                name = "Nutella Peanut Butter Waffle Sundae",
                description = "Crispy freshly baked waffle wedge loaded with Nutella, creamy peanut butter and vanilla gelato.",
                price = 260.0,
                isVeg = true,
                isBestseller = true,
                rating = 4.7,
                votes = 1400,
                category = "Desserts",
                imageUrl = "https://images.unsplash.com/photo-1551024709-8f23befc6f87?auto=format&fit=crop&w=400&q=80"
            )
        )
    )

    val foodCategories = listOf(
        Pair("Biryani", "https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?auto=format&fit=crop&w=150&q=80"),
        Pair("Burger", "https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=150&q=80"),
        Pair("Pizza", "https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=150&q=80"),
        Pair("Dosa", "https://images.unsplash.com/photo-1668236543090-82eba5ee5976?auto=format&fit=crop&w=150&q=80"),
        Pair("Rolls", "https://images.unsplash.com/photo-1626777552726-4a6b54c97e46?auto=format&fit=crop&w=150&q=80"),
        Pair("Noodles", "https://images.unsplash.com/photo-1569718212165-3a8278d5f624?auto=format&fit=crop&w=150&q=80"),
        Pair("Desserts", "https://images.unsplash.com/photo-1551024709-8f23befc6f87?auto=format&fit=crop&w=150&q=80"),
        Pair("Healthy", "https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=150&q=80")
    )
}
