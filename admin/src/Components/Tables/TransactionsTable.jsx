import { useState } from "react";
import { FaEye, FaTrash } from "react-icons/fa";
import { useNavigate } from "react-router-dom";
import "react-toastify/dist/ReactToastify.css";
import { toast } from "react-toastify";
import TableSearch from "../Common/TableSearch";
import useTableSearch from "../../Hooks/useTableSearch";

export default function TransactionsTable({ data }) {
  const [filterValue, setFilterValue] = useState('');
  const navigate = useNavigate();
  const { searchTerm, setSearchTerm, filteredData } = useTableSearch(data || [], [
    'sender_mobile',
    'merchant_id'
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

  return (
    <div className="overflow-x-auto">
      <div className="flex justify-between items-center mb-6 flex-col sm:flex-row gap-4">
        <div className="w-full">
          <TableSearch
            searchTerm={searchTerm}
            setSearchTerm={setSearchTerm}
            placeholder="Search Payments..."
          />
        </div>
        <div className="w-[80%]">
          <select
            className="w-full border border-gray-300 rounded-md px-3 py-2 text-sm shadow-sm"
            value={filterValue}
            onChange={(e) => setFilterValue(e.target.value)}
          >
            <option value="">All Status</option>
            <option value="SUCCESS">Success</option>
            <option value="FAILED">Failed</option>
          </select>
        </div>
      </div>

      <div className="mt-8 flex flex-col">
        <div>
          <table className="w-full table-fixed border-collapse border border-gray-300 font-body min-w-[1024px]">
            <thead>
              <tr className="bg-primary-gradient-opacity text-body_label">
                <th className="border px-3 py-2 text-center">Sender Mobile</th>
                <th className="border px-3 py-2 text-center">Sender Name</th>
                <th className="border px-3 py-2 text-center">Merchant Name</th>
                <th className="border px-3 py-2 text-center">Amount</th>
                <th className="border px-3 py-2 text-center">Status</th>
                <th className="border px-3 py-2 text-center">Transaction Time</th>
                <th className="border px-3 py-2 text-center">User Name</th>
                <th className="border px-3 py-2 text-center">Actions</th>
              </tr>
            </thead>
            <tbody>
              {filteredData.length > 0 ? (
                filteredData.map((item) => (
                  <tr key={item.id}>
                    <td className="border px-3 py-2 text-center text-sm">{item.sender_mobile}</td>
                    <td className="border px-3 py-2 text-center text-sm">
                     {item.user ? `${item.user.first_name} ${item.user.last_name}` : "-"}
                    </td>
                    <td className="border px-3 py-2 text-center text-sm">{item.merchant?.name}</td>
                    <td className="border px-3 py-2 text-center text-sm">{item.amount}</td>
                    <td className="border px-3 py-2 text-center text-sm">{item.status}</td>
                    <td className="border px-3 py-2 text-center text-sm">
                      {formatDate(item.transaction_time)}
                    </td>
                    <td className="border px-3 py-2 text-center text-sm">
                      {item.user ? `${item.user.first_name} ${item.user.last_name}` : "-"}
                    </td>
                    <td className="border px-3 py-2 text-center">
                      <div className="flex justify-center space-x-3">
                        <button className="p-2 bg-transparent hover:bg-gray-200 text-black rounded-full">
                          <FaEye size={20} />
                        </button>
                        <button className="p-2 bg-transparent hover:bg-red-100 text-red-600 rounded-full" title="Delete">
                          <FaTrash size={20} />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td colSpan="8" className="px-6 py-3 text-center text-sm text-gray-500 font-semibold bg-gray-100 border-t">
                    {searchTerm ? "No matching transaction found" : "No Transactions Available"}
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
