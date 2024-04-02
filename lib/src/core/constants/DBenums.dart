class DBenums {
  static const List<Map<String, String>> userRole = [
    {
      "ID": "1",
      "VALUE": "Owner",
    },
    {
      "ID": "2",
      "VALUE": "Manager",
    },
    {
      "ID": "3",
      "VALUE": "Delivery Boy",
    },
  ];

  static const Map<String, String> userRoleMap = {
    '1': 'Owner',
    '2': 'Manager',
    '3': 'Delivery Boy',
  };

  static const List<Map<String, String>> userType = [
    {
      "ID": "1",
      "VALUE": "Customer",
    },
    {
      "ID": "2",
      "VALUE": "Merchant",
    },
  ];

  static const Map<String, String> userTypeMap = {
    '1': 'Customer',
    '2': 'Merchant',
  };

  static const List<Map<String, String>> userGender = [
    {
      "ID": "1",
      "VALUE": "MALE",
    },
    {
      "ID": "2",
      "VALUE": "FEMALE",
    },
    {
      "ID": "3",
      "VALUE": "OTHERS",
    },
  ];

  static const Map<String, String> userGenderMap = {
    '1': 'MALE',
    '2': 'FEMALE',
    '3': 'OTHERS',
  };

  static const List<Map<String, String>> itemTaxType = [
    {
      "ID": "1",
      "VALUE": "Amount",
    },
    {
      "ID": "2",
      "VALUE": "Percentage",
    },
  ];

  static const Map<String, String> itemTaxTypeMap = {
    '1': 'Amount',
    '2': 'Percentage',
  };

  static const List<Map<String, String>> orderStatus = [
    {
      "ID": "1",
      "VALUE": "PreBook",
    },
    {
      "ID": "2",
      "VALUE": "Pending",
    },
    {
      "ID": "3",
      "VALUE": "Rejected",
    },
    {
      "ID": "4",
      "VALUE": "In Progress",
    },
    {
      "ID": "5",
      "VALUE": "Awaiting Delivery",
    },
    {
      "ID": "6",
      "VALUE": "Out For Delivery",
    },
    {
      "ID": "7",
      "VALUE": "Delivered",
    },
  ];

  static const Map<String, String> orderStatusMap = {
    '1': 'PreBook',
    '2': 'Pending',
    '3': 'Rejected',
    '4': 'In Progress',
    '5': 'Awaiting Delivery',
    '6': 'Out For Delivery',
    '7': 'Delivered',
  };
}