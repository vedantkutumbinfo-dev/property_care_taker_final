class ApiConstants {
  static const String serverUrl = "http://65.2.125.221:3000";
  static const String baseUrl = "$serverUrl/api";
  // Base URL for viewing uploaded files (images / pdfs)
  static const String fileBaseUrl = "http://65.2.125.221:3000";

  // static const String baseUrl = "http://13.201.30.127:3000/api";

  //static const String baseUrl = "https://pct-backend-production-e752.up.railway.app/api";

  // Broker endpoints
  static const String brokerLogin = "$baseUrl/broker/login";
  static const String brokerRegister = "$baseUrl/broker/register";
  static const String brokerForgotPassword = "$baseUrl/broker/forgot-password";
  static const String brokerVerifyOtp = "$baseUrl/broker/verify-otp";
  static const String brokerChangePassword = "$baseUrl/broker/change-password";
  static const String brokerEditProfile = "$baseUrl/broker/edit-profile";
  static const String addTenant = "$baseUrl/broker/add-tenent";
  static const String fetchAllBrokerById =
      "$baseUrl/broker/fetch-all-tenents-broker";
  static const String fetchAllTenents = "$baseUrl/broker/fetch-all-tenents";
  static const String fetchBrokerProfile = "$baseUrl/broker/profile";

  // static const String fetchAllRegTenents = "$baseUrl/broker/fetch-all-tenents-broker";

  // Tenant endpoints
  static const String tenantLogin = "$baseUrl/tenent/login";
  static const String tenantRegister = "$baseUrl/tenent/register";
  static const String tenantForgotPassword = "$baseUrl/tenent/forgot-password";
  static const String tenantVerifyOtp = "$baseUrl/tenent/verify-otp";
  static const String tenantChangePassword = "$baseUrl/tenent/change-password";
  static const String tenantEditProfile = "$baseUrl/tenent/edit-profile";
  static const String tenantDocs = "$baseUrl/broker/tenent-docs";
  static const String tenantProfile = "$baseUrl/tenent/profile";
  static const String forgotPassword = "$baseUrl/tenent/forgot-password";
  static const String fetchTenentProfile = "$baseUrl/tenent/profile";

  // Property APIs
  static const String addProperty = "$baseUrl/property/add";
  static const String propertyAddNewFlat = "$baseUrl/property/add-flat";
  static const String fetchPropertyById = "$baseUrl/property/fetch";
  static const String fetchAllProperties = "$baseUrl/property/fetch-all";
  static const String deleteProperty = "$baseUrl/property/delete";
  static const String editProperty = "$baseUrl/property/edit-appartment";

  // Apartment / Flat APIs
  static const String editApartmentFlat = "$baseUrl/property/edit-flat";
  static const String deleteApartmentFlat = "$baseUrl/property/remove-flat";
  static const String editWing = "$baseUrl/property/edit-wing";
  static const String updateFlatStatus = "$baseUrl/property/update-flat-status";

  //Edit
  static const String editApartmentName = "YOUR_API/editAppartmentNameAdd";
static const String editHouseName = "$baseUrl/house/edit-house";
static const String editPGName = "$baseUrl/pg/edit-pg"; // if exists

  // House APIs
  static const String addHouse = "$baseUrl/house/add";
  static const String fetchHouseById = "$baseUrl/house/fetch";
  static const String fetchAllHouse = "$baseUrl/house/fetch-all";
  static const String getFlatHistory = "$baseUrl/history/flat";
  static const String deleteHouse = "$baseUrl/house/delete";


  // House / Flat APIs
  static const String editHouseFlat = "$baseUrl/house/edit-flat";
  static const String deleteHouseFlat = "$baseUrl/house/remove-flat";
  static const String addHouseFlat = "$baseUrl/house/add-flat";

  // House / Flat APIs
  static const String addFlat = "$baseUrl/house/add-flat";

  // PG APIs
  static const String addPG = "$baseUrl/pg/add";
  static const String pgAddNewFlat = "$baseUrl/pg/add-new-flats";
  static const String fetchPGById = "$baseUrl/pg/fetch";
  static const String fetchAllPGs = "$baseUrl/pg/fetch-all";
  static const String addRemoveBed = "$baseUrl/pg/add-remove-bed";
  static const String editFlat = "$baseUrl/pg/edit-flat";
  static const updateTenantOrStatus = "$baseUrl/pg/assign-tenent";
  static const String editPgBed = "$baseUrl/pg/edit-bed";
  static const String getBedHistory = "$baseUrl/history/bed";

  static const String fetchPg = "$baseUrl/pg/fetch";
  static const String addFlatsWithRooms = "$baseUrl/pg/add-flat";
  static const String removeRoom = "$baseUrl/pg/remove-room";
  static const String deletePG = "$baseUrl/pg/delete";


  // Bank APIs
  static const String addBank = "$baseUrl/bank/add-bank";
  static const String editBank = "$baseUrl/bank/edit-bank";
  static const String fetchBankById = "$baseUrl/bank/fetch-bank-id";
  static const String fetchAllBank = "$baseUrl/bank/fetch-all";

  // Common
  static const String fetchBrokerTenantProperty =
      "$baseUrl/broker/fetch-broker-tenent-property";
  static const String editTenantProfile = "$baseUrl/tenent/edit-profile";
}
