// Category
class Constants {
  // API
  static const String workflow = "workflow";
  static const String action = "action";

  static const String status = "STATUS";
  static const String orderPaymentStatus = "ORDER_PAYMENT_STATUS";
  static const String statusMessage = "STATUS_MESSAGE";
  static const String statusCode = "STATUS_CODE";
  static const String data = "DATA";
  static const String items = "ITEMS";
  static const String itemCount = "ITEM_COUNT";
  static const String itemStart = "ITEM_START";
  static const String itemEnd = "ITEM_END";
  static const String itemPageSize = "ITEM_PAGE_SIZE";
  static const String limit = 'LIMIT';
  static const String offset = 'OFFSET';

  static const String userId = 'USER_ID';

  // Merchant
  static const String merchId = 'MERCH_ID';

  // Menu
  static const String menuId = 'MENU_ID';

  // UserType
  static const String userTypeMerchant = "Merchant";
  static const String userTypeCustomer = "Customer";

  // UserRole
  static const String userRoleOwner = 'Owner';
  static const String userRoleManager = 'Manager';
  static const String userRoleDeliveryBoy = 'Delivery Boy';

  // Order
  static const String orderStatusPreBook = 'PreBook';
  static const String orderStatusPending = 'Pending';
  static const String orderStatusRejected = 'Rejected';
  static const String orderStatusInProgress = 'In Progress';
  static const String orderStatusAwaitingDelivery = 'Awaiting Delivery';
  static const String orderStatusOutForDelivery = 'Out For Delivery';
  static const String orderStatusDelivered = 'Delivered';

  // Order
  static const String deliveryStatusAssigned = 'Assigned';
  static const String deliveryStatusInProgress = 'In Progress';
  static const String deliveryStatusDelivered = 'Delivered';
  static const String deliveryStatusCancelled = 'Cancelled';

  //Payment
  static const String orderPaymentStatusNotRequested = 'Not Requested';
  static const String orderPaymentStatusRequested = 'Requested';
  static const String orderPaymentStatusRecived = 'Recived';
  static const String orderPaymentStatusCanceled = 'Canceled';

  // Category
  // static const String categoryName = 'CAT_NAME';
  // static const String categoryStatus = 'CAT_STATUS';
}
