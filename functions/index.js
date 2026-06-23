const express = require("express");
const cors = require("cors");
const Razorpay = require("razorpay");
const functions = require("firebase-functions");

const app = express();

// Global Middleware Config
app.use(cors({ origin: true }));
app.options('*', cors()); 
app.use(express.json());

// FIXED: Created a helper function to initialize Razorpay safely inside the route handler
function getRazorpayInstance() {
  return new Razorpay({
    key_id: process.env.RAZORPAY_KEY_ID || "rzp_test_STQaRz7pOmN9OT",
    key_secret: process.env.RAZORPAY_KEY_SECRET || "IgcwwCcgFS8JRKc75qSx0qF6",
  });
}

// Main Route Target Endpoint
app.post("/createRazorpayOrder", async (req, res) => {
  const orderAmount = req.body.amount || 150.00;
  const description = req.body.serviceType || "Waste Disposal Service";

  const trackingOptions = {
    amount: Math.round(orderAmount * 100), // Razorpay requires absolute smallest currency subunit (Paise)
    currency: "INR",
    receipt: `order_rcpt_${Date.now()}`,
    notes: {
      serviceType: description
    }
  };

  try {
    // FIXED: Instantiate cleanly right before making the API order request
    const razorpay = getRazorpayInstance();
    const freshOrder = await razorpay.orders.create(trackingOptions);
    
    return res.status(200).json({
      success: true,
      orderId: freshOrder.id,
      amount: freshOrder.amount,
      currency: freshOrder.currency
    });
  } catch (err) {
    console.error("Order Creation Event Halted:", err);
    return res.status(500).json({ 
      success: false, 
      message: err.message 
    });
  }
});

exports.api = functions.https.onRequest(app);