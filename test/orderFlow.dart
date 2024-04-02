Map response = {
  "actions": [
    {
      "actionType": "actionList",
      "actionId": "init",
      "actionList": [
        {
          "actionType": "api",
          "actionId": "getMerchDetails",
          "actionParams": {
            "action": "merch",
            "workflow": "details",
            "data": {
              "MERCH_UNIQUE_URL": ":UNIQUE_CRED",
            },
            "responseKey": "MERCH_DETAILS",
          }
        },
        {
          "actionType": "addMessage",
          "actionId": "getMerchDetails",
          "actionParams": {
            "action": "merch",
            "workflow": "details",
            "data": {
              "MERCH_UNIQUE_URL": ":UNIQUE_CRED",
            },
            "responseKey": "MERCH_DETAILS",
          }
        }

      ],
    },
    {
      "actionType": "messageFlow",
      "actionId": "showMainMenu",
      "actionList": [],
    },
    {}
  ],
};

enum ActionType {
  actionList,
  navigate,
  api,
  setSuggestions,
  addMessage,
  removeMessage,
  refreshUI,
  setData,
}
