import { useState } from "react"
import { FaPen, FaEye, FaTrash } from "react-icons/fa";
import { useNavigate } from "react-router-dom";
import "react-toastify/dist/ReactToastify.css";
import { delete_customer } from "../../Api/CustomerAPI";
import { toast } from "react-toastify";
import TableSearch from "../Common/TableSearch";
import useTableSearch from "../../Hooks/useTableSearch";
import { Images } from "../../assets/Images/images";

export default function CustomerTable({ data }) {
  const [filterValue, setFilterValue] = useState('');
  const navigate = useNavigate();
  const [showDeleteModal, setShowDeleteModal] = useState(false);
  const [selectedCustomer, setSelectedCustomer] = useState(null);
  const { searchTerm, setSearchTerm, filteredData } = useTableSearch(
    data.map((item) => ({
      ...item,
      full_name: `${item.first_name} ${item.last_name}`.toLowerCase()
    })), 
    ['mobile_number', 'email', 'full_name']
  );

  // const handleCreateNewCustomer = () => {
  //   navigate(`/superadmin/customers/create`);
  // };

  const handleEditCustomer = (customer_mobile) => {
    navigate(`/superadmin/customers/${customer_mobile}/update`);
  };

  const handleViewCustomer = (customer_mobile) => {
    navigate(`/superadmin/customers/${customer_mobile}/view`);
  };

  // const handleActiveInactiveCustomer = async (customer_id, status) => {
  //   try {
  //     const response = await update_customer({
  //       customer_id: customer_id,
  //       status: status,
  //     });
  //     if (response?.status === 200) {
  //       console.log(response.data.customer);
  //       toast.success("Customer Status is Changed Successfully");
  //       navigate(0);
  //     }
  //   } catch (error) {
  //     toast.error(error.response.data.message || "Internal Error");
  //   }
  // };

  const handleDeleteCustomer = (mobile_number) => {
    const customer = data.find((c) => c.mobile_number === mobile_number);
    setSelectedCustomer(customer);
    setShowDeleteModal(true);
  };

  const confirmDeleteCustomer = async () => {
    try {
      const response = await delete_customer(selectedCustomer.mobile_number);
      console.log(response)
      if (response?.status === 200) {
        toast.success("Customer deleted successfully!");
        setShowDeleteModal(false);
        setSelectedCustomer(null);
        navigate(0);
      }
    } catch (error) {
      toast.error(error?.response?.data?.message || "Failed to delete customer.");
    }
  };

  return (
    <div className="overflow-x-auto">
      <div className="flex justify-between items-center mb-6 flex-col sm:flex-row gap-4">
        <div className="w-full">
          <TableSearch
            searchTerm={searchTerm}
            setSearchTerm={setSearchTerm}
            placeholder="Search Mobile, Name, Email..."
          />
        </div>
        <div className="w-[80%]">
          <select
            className="w-full border border-gray-300 rounded-md px-3 py-2 text-sm shadow-sm"
            value={filterValue}
            onChange={(e) => setFilterValue(e.target.value)}
          >
            <option value="">All Status</option>
            <option value="ACTIVE">Active</option>
            <option value="INACTIVE">Inactive</option>
          </select>
        </div>
        {/* <div className="w-[40%]">
          <button
            className="mobile_primary-btn md:tab_primary-btn lg:primary-btn w-full"
            onClick={handleCreateNewCustomer}
          >
            Add New Customer
          </button>
        </div> */}
      </div>
      <div className="mt-8 flex flex-col">
        <div>
          <table className="w-full table-fixed border-collapse border border-gray-300 font-body min-w-[1024px]">
            <thead>
              <tr className="bg-primary-gradient-opacity text-body_label">
                <th className="border px-3 py-2 text-center">Mobile Number</th>
                <th className="border px-3 py-2 text-center">Customer Name</th>
                <th className="border px-3 py-2 text-center">Email</th>
                <th className="border px-3 py-2 text-center">DOB</th>
                <th className="border px-3 py-2 text-center">Purchased Giftcards</th>
                <th className="border px-3 py-2 text-center">Sent Giftcards</th>
                <th className="border px-3 py-2 text-center">Status</th>
                <th className="border px-3 py-2 text-center">Actions</th>
              </tr>
            </thead>
            <tbody>
              {filteredData.length > 0 ? (
                filteredData.map((customer) => {
                  const purchasedCount = customer.giftcards.filter(gc => gc.status === 'PURCHASED').length || 0;
                  console.log("purchased", purchasedCount)
                  const sentCount = customer.giftcards.filter(gc => gc.status === 'SENT').length;
                  const cartCount = customer.giftcards.filter(gc => gc.status === 'CART').length;
                  
                  return (
                    <tr key={customer.user_id}>
                      <td className="border px-3 py-2 text-left text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                        <div className="flex items-center gap-3">
                          <img
                            src={customer.profile_picture || Images.DefaultAvatar}
                            className="rounded-full w-[42px] h-[42px]"
                            alt={`${customer.first_name} ${customer.last_name}`}
                          />
                          <span>{customer.mobile_number}</span>
                        </div>
                      </td>
                      <td className="border px-3 py-0 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                        {customer.first_name} {customer.last_name}
                      </td>
                      <td className="border px-3 py-0 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                        {customer.email}
                      </td>
                      <td className="border px-3 py-0 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                        {customer.dob}
                      </td>
                      <td className="border px-3 py-0 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                        {purchasedCount}
                      </td>
                      <td className="border px-3 py-0 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                        {sentCount}
                      </td>
                      <td className="border px-3  py-0 flex justify-center items-center h-[6rem] text-sm xl:text-md">
                        <button
                          className={`${customer.status === "ACTIVE"
                            ? "bg-green-100 text-green-500 px-4 py-1 rounded text-mobile_body_bold w-[80px]"
                            : customer.status === "INACTIVE"
                              ? "bg-red-100 text-red-500 px-4 py-1 roundedl text-mobile_body_bold w-[80px]"
                              : "bg-gray-200 text-gray-700 px-4 py-1 rounded text-mobile_body_bold w-[80px]"
                            }`}
                        >
                          {customer.status}
                        </button>
                      </td>
                      <td className="border px-3 py-0 text-center">
                        <div className="flex justify-center space-x-3">
                          <button
                            onClick={() => handleEditCustomer(customer.mobile_number)}
                            disabled={customer.status === "INACTIVE"}
                            className={`p-2 rounded-full ${
                              customer.status === "INACTIVE"
                                ? "opacity-50 cursor-not-allowed bg-gray-200"
                                : "bg-transparent hover:bg-gray-200 text-black"
                            }`}
                          >
                            <FaPen size={20} />
                          </button>

                          <button
                            onClick={() => handleViewCustomer(customer.mobile_number)}
                            className="p-2 bg-transparent hover:bg-gray-200 text-black rounded-full"
                          >
                            <FaEye size={20} />
                          </button>

                          <button
                            onClick={() => handleDeleteCustomer(customer.mobile_number)}
                            className="p-2 bg-transparent hover:bg-red-100 text-red-600 rounded-full"
                            title="Delete Customer"
                          >
                            <FaTrash size={20} />
                          </button>
                        </div>
                      </td>
                    </tr>
                  )
                })
              ) : (
                <tr>
                  <td
                    colSpan="8"
                    className="px-6 py-3 text-center text-sm text-gray-500 font-semibold bg-gray-100 border-t">
                    {searchTerm ? "No matching customer found" : "No Registered Customers"}
                  </td>
                </tr>
              )
            }
            </tbody>
          </table>
        </div>
      </div>

      {showDeleteModal && selectedCustomer && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-50">
          <div className="bg-white rounded-lg shadow-lg p-6 w-[90%] max-w-md text-center">
            <h2 className="text-lg font-semibold mb-4">Confirm Deletion</h2>
            <p className="mb-6">
              Are you sure you want to delete <span className="font-bold">{selectedCustomer.first_name} {selectedCustomer.last_name}</span>?
            </p>
            <div className="flex justify-center gap-4">
              <button
                className="px-4 py-2 bg-red-500 text-white rounded hover:bg-red-600"
                onClick={() => confirmDeleteCustomer()}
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
    </div>
  );
}
