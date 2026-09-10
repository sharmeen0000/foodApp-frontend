package com.example

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.compose.animation.Crossfade
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import com.example.ui.screens.*
import com.example.ui.theme.MyApplicationTheme
import com.example.viewmodel.FoodExViewModel
import com.example.viewmodel.Screen

class MainActivity : ComponentActivity() {

    private val viewModel: FoodExViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            MyApplicationTheme {
                Surface(
                    modifier = Modifier.fillMaxSize(),
                    color = Color(0xFFFAFAFA)
                ) {
                    FoodExApp(viewModel = viewModel)
                }
            }
        }
    }
}

@Composable
fun FoodExApp(viewModel: FoodExViewModel) {
    val currentScreen by viewModel.currentScreen.collectAsState()

    Crossfade(targetState = currentScreen, label = "screen_transition") { screen ->
        when (screen) {
            is Screen.Home -> {
                HomeScreen(viewModel = viewModel)
            }
            is Screen.RestaurantDetail -> {
                RestaurantDetailScreen(
                    restaurantId = screen.restaurantId,
                    viewModel = viewModel
                )
            }
            is Screen.Cart -> {
                CartScreen(viewModel = viewModel)
            }
            is Screen.OrderTracking -> {
                OrderTrackingScreen(
                    orderId = screen.orderId,
                    viewModel = viewModel
                )
            }
            is Screen.Profile -> {
                ProfileScreen(viewModel = viewModel)
            }
            is Screen.OrderHistory -> {
                ProfileScreen(viewModel = viewModel)
            }
        }
    }
}

