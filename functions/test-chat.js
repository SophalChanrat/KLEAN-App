/**
 * Chat Test Script
 * Run this script while the emulator is running to test the chatbot
 * Usage: node test-chat.js "Your message here"
 */

const http = require("http");

const message = process.argv[2] || "Hello, can you recommend a good restaurant?";

const postData = JSON.stringify({ message });

const options = {
  hostname: "127.0.0.1",
  port: 5001,
  path: "/klean-ba62e/us-central1/api/chat",
  method: "POST",
  headers: {
    "Content-Type": "application/json",
    "Content-Length": Buffer.byteLength(postData),
  },
};

console.log("💬 Sending chat message to Firebase Functions emulator...");
console.log(`   Message: "${message}"`);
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
      console.log("\n🤖 Bot Response:", json.reply || json.response || json.message || JSON.stringify(json, null, 2));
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

req.write(postData);
req.end();
