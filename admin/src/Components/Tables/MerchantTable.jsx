import { useState } from "react";
import { FaPen, FaEye, FaTrash } from "react-icons/fa";
import { useNavigate } from "react-router-dom";
import "react-toastify/dist/ReactToastify.css";
import { toast } from "react-toastify";
import TableSearch from "../Common/TableSearch";
import useTableSearch from "../../Hooks/useTableSearch";
import { create_merchant, delete_merchant } from "../../Api/MerchantAPI";

export default function CustomerTable({ data }) {
  const navigate = useNavigate();
  const [filterValue, setFilterValue] = useState("");
  const [showPopup, setShowPopup] = useState(false);
  const [merchantName, setMerchantName] = useState("");
  const [icon, setIcon] = useState(null);
  const [image, setImage] = useState(null);
  const [showDeleteModal, setShowDeleteModal] = useState(false);
  const [selectedMerchant, setSelectedMerchant] = useState(null);
  const { searchTerm, setSearchTerm, filteredData } = useTableSearch(
    data || [],
    ["name", "branch", "merchantCategories"]
  );

  const handleCreateMerchant = (merchant_id) => {
    navigate(`/superadmin/merchants/create`);
  };

  const handleEditMerchant = (merchant_id) => {
    navigate(`/superadmin/merchants/${merchant_id}/update`);
  };

  const handleViewMerchant = (merchant_id) => {
    navigate(`/superadmin/merchants/${merchant_id}/view`);
  };

  const handleCreate = async () => {
    const formData = new FormData();
    formData.append("name", merchantName);
    if (icon) formData.append("logo", icon);
    if (image) formData.append("image", image);
    try {
      await create_merchant(formData);
      setShowPopup(false);
      setMerchantName("");
      setIcon(null);
      setImage(null);
      navigate(0);
    } catch (error) {
      console.error("Failed to create merchant:", error);
      toast.error(
        error?.response?.data?.message || "Failed to create merchant"
      );
    }
  };

  const handleDeleteMerchant = (id) => {
    const merchant = data.find((m) => m.id === id);
    setSelectedMerchant(merchant);
    setShowDeleteModal(true);
  };

  const confirmDeleteMerchant = async () => {
    try {
      const response = await delete_merchant(selectedMerchant.id);
      console.log(response);
      if (response?.status === 200) {
        toast.success("Merchant deleted successfully!");
        setShowDeleteModal(false);
        setSelectedMerchant(null);
        navigate(0);
      }
    } catch (error) {
      toast.error(
        error?.response?.data?.message || "Failed to delete merchant."
      );
    }
  };

  return (
    <div className="overflow-x-auto">
      <div className="flex justify-between items-center mb-6 flex-col sm:flex-row gap-4">
        <div className="w-full">
          <TableSearch
            searchTerm={searchTerm}
            setSearchTerm={setSearchTerm}
            placeholder="Search Merchant..."
          />
        </div>
        {/* <div className="w-[80%]">
          <select
            className="w-full border border-gray-300 rounded-md px-3 py-2 text-sm shadow-sm"
            value={filterValue}
            onChange={(e) => setFilterValue(e.target.value)}
          >
            <option value="">All Status</option>
            <option value="ACTIVE">Active</option>
            <option value="INACTIVE">Inactive</option>
          </select>
        </div> */}
        <div className="w-[40%]">
          <button
            className="mobile_primary-btn md:tab_primary-btn lg:primary-btn w-full"
            onClick={() => handleCreateMerchant()}
          >
            Add New Merchant
          </button>
        </div>
      </div>
      <div className="mt-8 flex flex-col">
        <div>
          <table className="w-full table-fixed border-collapse border border-gray-300 font-body min-w-[1024px]">
            <thead>
              <tr className="bg-primary-gradient-opacity text-body_label">
                <th className="border px-3 py-2 text-center">Company Name</th>
                <th className="border px-3 py-2 text-center">
                  Head Office Location
                </th>
                <th className="border px-3 py-2 text-center">Categories</th>
                <th className="border w-[10%] px-3 py-2 text-center">
                  Total Gift cards
                </th>
                <th className="border w-[10%] px-3 py-2 text-center">
                  Status
                </th>
                <th className="border px-3 py-2 text-center">Actions</th>
              </tr>
            </thead>
            <tbody>
              {filteredData.length > 0 ? (
                filteredData.map((merchant) => (
                  <tr key={merchant.id}>
                    <td className="border px-3 py-0 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      <span className="flex items-center gap-8 py-2">
                        {" "}
                        <img
                          src={merchant.image}
                          className="rounded-full w-[42px] h-[42px]"
                          alt=""
                        />
                        <span className="flex flex-col text-left">
                          <span>{merchant.name}</span>{" "}
                          <span className="text-[11px] text-gray-400">
                            BRC Number: {merchant.brc_number}
                          </span>
                        </span>
                      </span>
                    </td>
                    <td className="border px-3 py-0 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      {merchant.branch}
                    </td>
                    <td className="border px-3 py-0 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      <div>
                        {merchant.merchantCategories.map((mc, index) => (
                          <div key={index}>{mc.category.name}</div>
                        ))}
                      </div>
                    </td>
                    <td className="border px-3 py-0 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      {merchant.giftcards.length}
                    </td>
                    <td className="border px-3  py-0 flex justify-center items-center h-[6rem] text-sm xl:text-md">
                        <button
                          className={`${merchant.status === "ACTIVE"
                            ? "bg-green-100 text-green-500 px-4 py-1 rounded text-mobile_body_bold w-[80px]"
                            : merchant.status === "INACTIVE"
                              ? "bg-red-100 text-red-500 px-4 py-1 roundedl text-mobile_body_bold w-[80px]"
                              : "bg-gray-200 text-gray-700 px-4 py-1 rounded text-mobile_body_bold w-[80px]"
                            }`}
                        >
                          {merchant.status}
                        </button>
                      </td>
                    <td className="border px-3 py-0 text-center">
                      <div className="flex justify-center space-x-3">
                      <button
                            onClick={() => handleEditMerchant(merchant.id)}
                            disabled={merchant.status === "INACTIVE"}
                            className={`p-2 rounded-full ${
                              merchant.status === "INACTIVE"
                                ? "opacity-50 cursor-not-allowed bg-gray-200"
                                : "bg-transparent hover:bg-gray-200 text-black"
                            }`}
                          >
                            <FaPen size={20} />
                          </button>

                          <button
                            onClick={() => handleViewMerchant(merchant.id)}
                            className="p-2 bg-transparent hover:bg-gray-200 text-black rounded-full"
                          >
                            <FaEye size={20} />
                          </button>

                        <button
                          onClick={() => handleDeleteMerchant(merchant.id)}
                          className="p-2 bg-transparent hover:bg-red-100 text-red-600 rounded-full"
                          title="Delete Customer"
                        >
                          <FaTrash size={20} />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td
                    colSpan="6"
                    className="px-6 py-3 text-center text-sm text-gray-500 font-semibold bg-gray-100 border-t"
                  >
                    {searchTerm
                      ? "No matching Merchant found"
                      : "No Registered Merchants"}
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>

      {showDeleteModal && selectedMerchant && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-50">
          <div className="bg-white rounded-lg shadow-lg p-6 w-[90%] max-w-md text-center">
            <h2 className="text-lg font-semibold mb-4">Confirm Deletion</h2>
            <p className="mb-6">
              Are you sure you want to delete{" "}
              <span className="font-bold">{selectedMerchant.name}</span>?
            </p>
            <div className="flex justify-center gap-4">
              <button
                className="px-4 py-2 bg-red-500 text-white rounded hover:bg-red-600"
                onClick={() => confirmDeleteMerchant()}
              >
                Yes, Delete
              </button>
              <button
                className="px-4 py-2 bg-gray-300 text-black rounded hover:bg-gray-400"
                onClick={() => setShowDeleteModal(false)}
              >
                Cancel
              </button>
            </div>
          </div>
        </div>
      )}

      {showPopup && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 backdrop-blur-sm">
          <div className="bg-white w-full max-w-lg rounded-2xl p-6 sm:p-8 shadow-2xl transform transition-all duration-300 animate-fade-in">
            <div className="flex justify-between items-center mb-6">
              <h2 className="text-2xl font-semibold text-gray-800">
                Add New Merchant
              </h2>
              <button
                onClick={() => setShowPopup(false)}
                className="text-gray-500 hover:text-red-500 transition"
              >
                ✕
              </button>
            </div>

            <div className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">
                  Merchant Name
                </label>
                <input
                  type="text"
                  value={merchantName}
                  onChange={(e) => setMerchantName(e.target.value)}
                  placeholder="e.g., LadyJ"
                  className="w-full px-4 py-2 border rounded-lg shadow-sm focus:ring-2 focus:ring-primary focus:outline-none"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">
                  Merchant Icon
                </label>
                <input
                  type="file"
                  accept="image/*"
                  onChange={(e) => setIcon(e.target.files[0])}
                  className="w-full border rounded-lg p-2 text-sm file:mr-4 file:py-1 file:px-3 file:border-0 file:text-white file:bg-secondary-gradient file:rounded-md"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-1">
                  Merchant Image
                </label>
                <input
                  type="file"
                  accept="image/*"
                  onChange={(e) => setImage(e.target.files[0])}
                  className="w-full border rounded-lg p-2 text-sm file:mr-4 file:py-1 file:px-3 file:border-0 file:text-white file:bg-secondary-gradient file:rounded-md"
                />
              </div>
            </div>

            <div className="flex justify-end mt-6 gap-3">
              <button
                onClick={() => setShowPopup(false)}
                className="px-4 py-2 text-gray-600 bg-gray-100 rounded-lg hover:bg-gray-200 transition"
              >
                Cancel
              </button>
              <button
                onClick={handleCreate}
                className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition font-semibold"
              >
                Create
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
