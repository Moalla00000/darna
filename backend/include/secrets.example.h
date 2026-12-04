#pragma once
#include <IPAddress.h>

// =============================================================================
// Darna — ESP32 Firmware Configuration
// =============================================================================
// Copy this file to `secrets.h` and fill in your own values:
//
//   cp backend/include/secrets.example.h backend/include/secrets.h
//
// `secrets.h` is gitignored. Never commit real credentials.
// -----------------------------------------------------------------------------

// --- Wi-Fi Credentials ---
// Your Wi-Fi network name (SSID) and password.
// The ESP32 only supports 2.4 GHz networks.
const char* const WIFI_SSID = "YOUR_WIFI_SSID";
const char* const WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";

// --- Static Network Configuration ---
// LOCAL_IP must be inside your router's subnet, outside its DHCP pool (or
// reserved for this device). It must match ESP32_BASE_URL in the Flutter
// app's frontend/.env file.
const IPAddress LOCAL_IP(192, 168, 1, 200);

// Your router's LAN IP address.
const IPAddress GATEWAY(192, 168, 1, 1);

// Subnet mask for your LAN.
const IPAddress SUBNET(255, 255, 255, 0);

// DNS servers.
const IPAddress PRIMARY_DNS(8, 8, 8, 8);
const IPAddress SECONDARY_DNS(8, 8, 4, 4);
