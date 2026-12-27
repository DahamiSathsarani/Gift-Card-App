import React from "react";
import { Routes, Route, Navigate } from "react-router-dom";
import Sidebar from "../Components/Menu Compnents/Sidebar";
import Navbar from "../Components/Menu Compnents/Navbar";
import AdminDashboard from "../Pages/admin/AdminDashboard";
import Customers from "../Pages/admin/CustomersPage";
import Merchants from "../Pages/admin/MerchantsPage";
import Giftcards from "../Pages/admin/GiftcardsPage";
import Transactions from "../Pages/admin/TransactionsPage";
import Complaints from "../Pages/admin/ComplaintsPage";
import Feedback from "../Pages/admin/FeedbackPage";
import CustomerEditPage from "../Pages/admin/CustomerEdit";
import { getAuthToken } from "../Helpers/LocalStorage";
import GiftcardCategoriesPage from "../Pages/admin/GiftcardCategoriesPage";
import CustomerViewPage from "../Pages/admin/CustomerViewPage";
import GiftcardViewPage from "../Pages/admin/GiftcardViewPage";
import MerchantViewPage from "../Pages/admin/MerchantViewPage";
import MerchantEdit from "../Pages/admin/MerchantEdit";

const AdminLayout = ({ children }) => {
  return (
    <div className="flex">
      <Sidebar userType="superadmin" toggleSidebar={() => {}} />
      <div className="flex-1 ml-20 xl:ml-64">
        <Navbar /> 
        <main className="p-4">{children}</main>
      </div>
    </div>
  );
};

function AdminRoute() {
  const isAuthenticated = !!getAuthToken();

  if (!isAuthenticated) {
    return <Navigate to="/login" />;
  }

  return (
    <Routes>
        <Route path="/" element={<Navigate to="dashboard" />} />
        <Route
            path="/dashboard"
            element={
            <AdminLayout>
                <AdminDashboard />
            </AdminLayout>
            }
        />
        <Route
            path="/customers"
            element={
            <AdminLayout>
                <Customers />
            </AdminLayout>
            }
        />
        <Route
            path="/customers/:customer_mobile/update"
            element={
            <AdminLayout>
                <CustomerEditPage />
            </AdminLayout>
            }
        />
        <Route
            path="/customers/:customer_mobile/view"
            element={
            <AdminLayout>
                <CustomerViewPage />
            </AdminLayout>
            }
        />
        <Route
            path="/merchants"
            element={
            <AdminLayout>
                <Merchants />
            </AdminLayout>
            }
        />
        <Route
            path="/merchants/:id/view"
            element={
            <AdminLayout>
                <MerchantViewPage />
            </AdminLayout>
            }
        />
        <Route
            path="/merchants/create"
            element={
            <AdminLayout>
                <MerchantEdit />
            </AdminLayout>
            }
        />
        <Route
            path="/merchants/:id/update"
            element={
            <AdminLayout>
                <MerchantEdit />
            </AdminLayout>
            }
        />
        <Route
            path="/giftcards"
            element={
            <AdminLayout>
                <Giftcards />
            </AdminLayout>
            }
        />
        <Route
            path="/giftcards/:id/view"
            element={
            <AdminLayout>
                <GiftcardViewPage />
            </AdminLayout>
            }
        />
        <Route
            path="/giftcards/categories"
            element={
            <AdminLayout>
                <GiftcardCategoriesPage />
            </AdminLayout>
            }
        />
        <Route
            path="/transactions"
            element={
            <AdminLayout>
                <Transactions />
            </AdminLayout>
            }
        />
        <Route
            path="/complaints"
            element={
            <AdminLayout>
                <Complaints />
            </AdminLayout>
            }
        />
        <Route
            path="/feedback"
            element={
            <AdminLayout>
                <Feedback />
            </AdminLayout>
            }
        />
    </Routes>
  );
}

export default AdminRoute;
