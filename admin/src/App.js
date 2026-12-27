import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import LoginPage from "./Pages/common/LoginPage";
import OtpVerificationPage from "./Pages/common/OtpVerificationPage";
import AdminRoute from "./Routes/AdminRoutes";
// import { getAuthToken } from "./Helpers/LocalStorage";
import { ToastContainer } from "react-toastify";
import "react-toastify/dist/ReactToastify.css";

function App() {
  // const isAuthenticated = !!getAuthToken();

  return (
    <Router>
       <ToastContainer position="top-right" autoClose={3000} />
      <Routes>
        <Route path="/login" element={<LoginPage />} />
        <Route path="/enter-otp" element={<OtpVerificationPage />} />
        <Route path="/superadmin/*" element={<AdminRoute />} />
        <Route path="*" element={<LoginPage />} />
        {/* <Route path="*" element={<Navigate to={isAuthenticated ? "/dashboard" : "/login"} />} /> */}
      </Routes>
    </Router>
  );
}

export default App;
