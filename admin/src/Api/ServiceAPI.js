import axios from "axios";
import { getAuthToken, removeAuthToken } from "../Helpers/LocalStorage";
import { setGlobalLoading } from "../Helpers/LoadingState";

const withAuth = (instance) => {
  instance.interceptors.request.use(
    (config) => {
      setGlobalLoading(true);
      const token = getAuthToken();

      if (token) {
        config.headers["Authorization"] = `Bearer ${token}`;
      }

      return config;
    },
    (error) => {
      setGlobalLoading(false);
      return Promise.reject(error);
    }
  );

  instance.interceptors.response.use(
    (response) => {
      setGlobalLoading(false);
      return response;
    },
    (error) => {
      setGlobalLoading(false);
      if (error.response?.status === 401) {
        removeAuthToken();
        if (window.location.pathname !== "/login") {
          window.location.href = "/login";
        }
      }
      return Promise.reject(error);
    }
  );

  return instance;
};

const adminAPI = withAuth(axios.create({ baseURL: "http://localhost:3007"}));
const userAPI = withAuth(axios.create({ baseURL: "http://localhost:3001"}));
const merchantAPI = withAuth(axios.create({ baseURL: "http://localhost:3002"}));
const giftcardAPI = withAuth(axios.create({ baseURL: "http://localhost:3003"}));
const transactionAPI = withAuth(axios.create({ baseURL: "http://localhost:3004"}));
const complaintAPI = withAuth(axios.create({ baseURL: "http://localhost:3008"}));
const notificationAPI = withAuth(axios.create({ baseURL: "http://localhost:3006"}));

export {
  adminAPI,
  userAPI,
  merchantAPI,
  giftcardAPI,
  transactionAPI,
  complaintAPI,
  notificationAPI,
};
