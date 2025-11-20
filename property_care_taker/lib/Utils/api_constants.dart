class ApiConstants {

  static const String baseUrl = "http://3.110.194.203:3000/api";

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
  static const String fetchAllBrokerById = "$baseUrl/broker/fetch-all-tenents-broker";
  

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

  // Property APIs
  static const String addProperty = "$baseUrl/property/add";
  static const String propertyAddNewFlat = "$baseUrl/property/add-flat";
  static const String fetchPropertyById = "$baseUrl/property/fetch";
  static const String fetchAllProperties = "$baseUrl/property/fetch-all";
  

  // House APIs
  static const String addHouse = "$baseUrl/house/add";
  static const String fetchHouseById = "$baseUrl/house/fetch";
  static const String fetchAllHouse = "$baseUrl/house/fetch-all";

  // PG APIs
  static const String addPG = "$baseUrl/pg/add";
  static const String pgAddNewFlat = "$baseUrl/pg/add-new-flats";
  static const String fetchPGById = "$baseUrl/pg/fetch";
  static const String fetchAllPGs = "$baseUrl/pg/fetch-all";

  // Bank APIs
  static const String addBank = "$baseUrl/bank/add-bank";
  static const String editBank = "$baseUrl/bank/edit-bank";
  static const String fetchBankById = "$baseUrl/bank/fetch-bank-id";
  static const String fetchAllBank = "$baseUrl/bank/fetch-all";

  // Common
  static const String fetchBrokerTenantProperty = "$baseUrl/broker/fetch-broker-tenent-property";
}
