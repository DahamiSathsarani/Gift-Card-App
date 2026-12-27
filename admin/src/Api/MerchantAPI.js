import MerchantsPage from "../Components/Tables/MerchantTable";
import { merchantAPI } from "./ServiceAPI";

export async function getMerchants() {
  try {
    return await merchantAPI.get("merchants/get-all");
  } catch (error) {
    console.error("Error Fetching Merchant Data");
    throw error;
  }
}

export async function getMerchant(id) {
  try {
    return await merchantAPI.get(`merchants/${id}`);
  } catch (error) {
    console.error("User Getting Error:", error.response?.data || error);
    throw error;
  }
}

export async function delete_merchant(id) {
  try {
    return await merchantAPI.delete(`merchants/delete/${id}`);
  } catch (error) {
    console.error("Merchant Delete Error:", error.response?.data || error);
    throw error;
  }
}

export async function create_merchant(formData) {
  try {
    return await merchantAPI.post("merchants/create", formData, {
      headers: {
        "Content-Type": "multipart/form-data",
      },
    });
  } catch (error) {
    console.error("Merchant create Error:", error.response?.data || error);
    throw error;
  }
}

export async function update_merchant(id, formData) {
  try {
    return await merchantAPI.put(`merchants/update/${id}`, formData, {
      headers: {
        "Content-Type": "multipart/form-data",
      },
    });
  } catch (error) {
    console.error("Merchant update Error:", error.response?.data || error);
    throw error;
  }
}