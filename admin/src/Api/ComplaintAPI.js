import { complaintAPI } from "./ServiceAPI";

export async function get_all_complaints() {
  try {
    return await complaintAPI.get("reports/get-all");
  } catch (error) {
    console.error("Complaints Getting Error:", error.response?.data || error);
    throw error;
  }
}