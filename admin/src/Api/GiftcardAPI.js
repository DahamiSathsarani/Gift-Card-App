import { giftcardAPI } from "./ServiceAPI";

export async function get_all_giftcards() {
  try {
    return await giftcardAPI.get("giftcards/get-all");
  } catch (error) {
    console.error("Giftcard get Error:", error.response?.data || error);
    throw error;
  }
}

export async function get_all_giftcard_categories() {
  try {
    return await giftcardAPI.get("giftcard-categories/get");
  } catch (error) {
    console.error("Giftcard get Error:", error.response?.data || error);
    throw error;
  }
}

export async function get_one_giftcard(id) {
  try {
    return await giftcardAPI.get(`giftcards/get-one/${id}`);
  } catch (error) {
    console.error("Giftcard get Error:", error.response?.data || error);
    throw error;
  }
}

export async function create_category(formData) {
  try {
    return await giftcardAPI.post("giftcard-categories/create", formData, {
      headers: {
        "Content-Type": "multipart/form-data",
      },
    });
  } catch (error) {
    console.error("Giftcard category create Error:", error.response?.data || error);
    throw error;
  }
}

export async function delete_category(id) {
  try {
    return await giftcardAPI.delete(`giftcard-categories/delete/${id}`);
  } catch (error) {
    console.error("Giftcard category Delete Error:", error.response?.data || error);
    throw error;
  }
}

export async function activate_category(id) {
  try {
    return await giftcardAPI.patch(`giftcard-categories/activate/${id}`);
  } catch (error) {
    console.error("Giftcard category Activate Error:", error.response?.data || error);
    throw error;
  }
}