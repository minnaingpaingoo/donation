const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.helloPayment = functions.https.onRequest((req, res) => {
  res.send("Firebase Payment Function is working ✅");
});
