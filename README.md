# WasteWise Kerala

WasteWise Kerala is an all-in-one smart waste management solution designed to streamline trash collection, recycling logistics, and civic accountability for residents and waste management workers across Kerala. By bridging the gap between local residents and municipal/private collection agents, WasteWise replaces legacy scheduling bottlenecks with an automated, localized mobile workflow.

---

## Key Features

* **Smart Scheduled Pickups:** Residents can request and schedule routine or custom waste category collections directly through a clean, intuitive localized user interface.
* **Secure Digital Payments:** Features an integrated local backend order creation mechanism tied safely to the Razorpay Payment Gateway API for processing instant digital fees via UPI, Credit/Debit cards, or NetBanking.
* **Reward Token System:** Includes a gamified local environmental reward portal where residents accumulate eco-points for consistent recycling habits and redeem them seamlessly for reward vouchers.
* **Multilingual Support:** Fully optimized localization frameworks natively built out in both English and Malayalam to ensure widespread civic accessibility.
* **Live Tracking & Driver Mapping:** Real-time synchronization powered by Cloud Firestore registers unassigned pickup tasks, dynamically alerts field collectors, and logs reference data pipelines under a modular state management architecture.

---

## Tech Stack & Architecture

* **Frontend:** Flutter SDK (Dart)
* **Routing & Architecture:** GoRouter, Feature-first modular directory layout
* **Database & Auth:** Google Firebase (Cloud Firestore & Authentication)
* **Backend Engine:** Firebase Cloud Functions running an Express.js Node.js instance
* **Payment Layer:** Native Razorpay Platform Integration Wrapper
