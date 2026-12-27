import { adminAPI } from "./ServiceAPI";

export async function user_create(formData) {
  try {
    return await adminAPI.post("admin/register", formData);
  } catch (error) {
    console.error("User Create Error:", error.response?.data || error);
    throw error;
  }
}
export async function user_login(formData) {
  try {
    return await adminAPI.post("/auth/login", formData);
  } catch (error) {
    console.error("User Login Error:", error.response?.data || error);
    throw error;
  }
}

export async function generateOtp(data) {
  try {
    return await adminAPI.post("/auth/generate-otp", data);
  } catch (error) {
    console.error("OTP Generation Error:", error.response?.data || error);
    throw error;
  }
}

export async function verifyOtp(data) {
  try {
    return await adminAPI.post("/auth/verify-otp", data);
  } catch (error) {
    console.error("OTP Verification Error:", error.response?.data || error);
    return "Network Error";
  }
}
