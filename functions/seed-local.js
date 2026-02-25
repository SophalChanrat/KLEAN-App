/**
 * Local Seeder Script
 * Run this script while the emulator is running to seed data
 * Usage: node seed-local.js
 */

const http = require("http");

const options = {
  hostname: "127.0.0.1",
  port: 5001,
  path: "/klean-ba62e/us-central1/api/seed",
  method: "POST",
  headers: {
    "Content-Type": "application/json",
  },
};

console.log("🌱 Sending seed request to Firebase Functions emulator...");
console.log(`   URL: http://${options.hostname}:${options.port}${options.path}`);

const req = http.request(options, (res) => {
  let data = "";

  res.on("data", (chunk) => {
    data += chunk;
  });

  res.on("end", () => {
    console.log(`\n📊 Status: ${res.statusCode}`);
    try {
      const json = JSON.parse(data);
      console.log("📄 Response:", JSON.stringify(json, null, 2));
    } catch (e) {
      console.log("📄 Response:", data);
    }
  });
});

req.on("error", (error) => {
  console.error("❌ Error:", error.message);
  console.log("\n💡 Make sure the Firebase Functions emulator is running:");
  console.log("   firebase emulators:start --only functions");
});

req.end();
