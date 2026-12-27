import { userAPI } from "./ServiceAPI";

export async function get_all_customers() {
  try {
    return await userAPI.get("users/get-all");
  } catch (error) {
    console.error("Users Getting Error:", error.response?.data || error);
    throw error;
  }
}

export async function get_customer(mobile_number) {
  try {
    return await userAPI.get(`users/get-user/${mobile_number}`);
  } catch (error) {
    console.error("User Getting Error:", error.response?.data || error);
    throw error;
  }
}

export async function update_customer(formData) {
  try {
    const bodyFormData = new FormData();
    for (const key in formData) {
      if (formData.hasOwnProperty(key)) {
        bodyFormData.append(key, formData[key]);
      }
    }

    return await userAPI.put(`users/update-user`, bodyFormData, {
      headers: {
        'Content-Type': 'multipart/form-data', 
      },
    });
  } catch (error) {
    console.error("User Update Error:", error.response?.data || error);
    throw error;
  }
}

export async function delete_customer(mobile_number) {
  try {
    return await userAPI.patch(`users/delete/${mobile_number}`);
  } catch (error) {
    console.error("User Delete Error:", error.response?.data || error);
    throw error;
  }
}

export async function get_all_feedbacks() {
  try {
    return await userAPI.get("ratings/get-all");
  } catch (error) {
    console.error("Get user ratings Error:", error.response?.data || error);
    throw error;
  }
}