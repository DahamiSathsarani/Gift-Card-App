import { transactionAPI } from "./ServiceAPI";

export async function get_all_transactions() {
  try {
    return await transactionAPI.get("transactions/get-all");
  } catch (error) {
    console.error("Transactions get Error:", error.response?.data || error);
    throw error;
  }
}