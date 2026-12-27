import { useState } from "react"
import { FaPen, FaEye, FaTrash } from "react-icons/fa";
import { useNavigate } from "react-router-dom";
import "react-toastify/dist/ReactToastify.css";
// import { update_customer } from "../../Api/CustomerAPI";
// import { toast } from "react-toastify";
import TableSearch from "../Common/TableSearch";
import useTableSearch from "../../Hooks/useTableSearch";

export default function GiftcardsTable({ data }) {
  const [filterValue, setFilterValue] = useState('');
  const navigate = useNavigate();
  const enrichedData = (data || []).map((item) => ({
    ...item,
    full_name: `${item.rece?.first_name ?? ""} ${item.sender?.last_name ?? ""}`.toLowerCase(),
  }));

  const { searchTerm, setSearchTerm, filteredData } = useTableSearch(enrichedData, [
    'sender_mobile',
    'full_name',
    'merchant.name',
  ]);

  function formatDate(dateString) {
    const options = {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hour12: true,
    };

    const date = new Date(dateString);
    return date.toLocaleString('en-US', options);
  }

   const handleViewGiftcard = (id) => {
    navigate(`/superadmin/giftcards/${id}/view`);
  };

  return (
    <div className="overflow-x-auto">
      <div className="flex justify-between items-center mb-6 flex-col sm:flex-row gap-4">
        <div className="w-full">
          <TableSearch
            searchTerm={searchTerm}
            setSearchTerm={setSearchTerm}
            placeholder="Search Mobile, Merchant..."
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
      </div>
      <div className="mt-8 flex flex-col">
        <div>
          <table className="w-full table-fixed border-collapse border border-gray-300 font-body min-w-[1024px]">
            <thead>
              <tr className="bg-primary-gradient-opacity text-body_label">
                <th className="border px-3 py-2 text-center">Sender Mobile</th>
                <th className="border px-3 py-2 text-center">Receiver Mobile</th>
                <th className="border px-3 py-2 text-center">Merchant</th>
                <th className="border px-3 py-2 text-center">Amount</th>
                <th className="border px-3 py-2 text-center">Purchased Date</th>
                <th className="border px-3 py-2 text-center">Expire Date</th>
                <th className="border px-3 py-2 text-center">Status</th>
                <th className="border px-3 py-2 text-center">Is Redeemed</th>
                <th className="border px-3 py-2 text-center">Actions</th>
              </tr>
            </thead>
            <tbody>
              {filteredData.length > 0 ? (
                filteredData.map((giftcard) => (
                  <tr key={giftcard.id}>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      <div className="flex flex-col items-center">
                        <span>{giftcard?.sender_mobile ?? "N/A"}</span>
                        <span className="text-[11px] text-gray-400">
                          Name: {giftcard?.sender?.first_name ?? ""} {giftcard?.sender?.last_name ?? ""}
                        </span>
                      </div>
                    </td>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      <div className="flex flex-col items-center">
                        <span>{giftcard?.receiver_mobile ?? "N/A"}</span>
                        <span className="text-[11px] text-gray-400">
                          Name: {giftcard.receiver ? `${giftcard.receiver?.first_name} ${giftcard.receiver?.last_name}` : "Unknown"}
                        </span>
                      </div>
                    </td>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      {giftcard?.merchant?.name ?? "N/A"}
                    </td>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      {giftcard?.amount ?? "N/A"}
                    </td>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      {giftcard?.purchased_date ? formatDate(giftcard.purchased_date) : "N/A"}
                    </td>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      {giftcard?.expire_date ? formatDate(giftcard.expire_date) : "N/A"}
                    </td>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      <button
                          className={`${giftcard.status === "SENT"
                            ? "bg-green-100 text-green-500 px-4 py-1 rounded text-mobile_body_bold"
                            : giftcard.status === "PURCHASED"
                              ? "bg-yellow-100 text-yellow-500 px-4 py-1 roundedl text-mobile_body_bold"
                              : "bg-gray-200 text-gray-700 px-4 py-1 rounded text-mobile_body_bold"
                            }`}
                        >
                          {giftcard.status}
                        </button>
                    </td>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      {giftcard?.is_redeemed == 1 ? "Yes" : "No"}
                    </td>
                    <td className="border px-3 py-2 text-center">
                      <div className="flex justify-center space-x-3">

                        <button
                          onClick={() => handleViewGiftcard(giftcard.id)}
                          className="p-2 bg-transparent hover:bg-gray-200 text-black rounded-full flex gap-2"
                        >
                          <FaEye size={20} /><p>View</p>
                        </button>

                        {/* <button
                          // onClick={() => handleDeleteGiftcard(giftcard.id)}
                          className="p-2 bg-transparent hover:bg-red-100 text-red-600 rounded-full"
                          title="Delete Customer"
                        >
                          <FaTrash size={20} />
                        </button> */}
                      </div>
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td
                    colSpan="9"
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
    </div>
  );
}
