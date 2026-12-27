import { useState } from "react"
import { FaPen, FaEye, FaTrash } from "react-icons/fa";
import { useNavigate } from "react-router-dom";
import "react-toastify/dist/ReactToastify.css";
// import { update_customer } from "../../Api/CustomerAPI";
// import { toast } from "react-toastify";
import TableSearch from "../Common/TableSearch";
import useTableSearch from "../../Hooks/useTableSearch";

export default function FeedbacksTable({ data }) {
  const [filterValue, setFilterValue] = useState('');
  const navigate = useNavigate();
  const enrichedData = (data || []).map((item) => ({
    ...item,
    full_name: `${item.rece?.first_name ?? ""} ${item.sender?.last_name ?? ""}`.toLowerCase(),
  }));

  const { searchTerm, setSearchTerm, filteredData } = useTableSearch(enrichedData, [
    'user.mobile_number',
    'full_name'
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
            placeholder="Search Mobile, Name..."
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
                <th className="border px-3 py-2 text-center">Customer Mobile</th>
                <th className="border px-3 py-2 text-center">Customer Name</th>
                <th className="border px-3 py-2 text-center">Rating</th>
                <th className="border px-3 py-2 text-center">Created Date</th>
              </tr>
            </thead>
            <tbody>
              {filteredData.length > 0 ? (
                filteredData.map((feedback) => (
                  <tr key={feedback.id}>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      <div className="flex flex-col items-center">
                        <span>{feedback.user.mobile_number}</span>
                      </div>
                    </td>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      <div className="flex flex-col items-center">
                        <span>{feedback.user.first_name} {feedback.user.last_name}</span>
                      </div>
                    </td>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      {feedback.rating}
                    </td>
                    <td className="border px-3 py-2 text-center text-sm xl:text-md cursor-pointer hover:bg-gray-100">
                      {formatDate(feedback.created_at)}
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td
                    colSpan="4"
                    className="px-6 py-3 text-center text-sm text-gray-500 font-semibold bg-gray-100 border-t">
                    {searchTerm ? "No matching feedback found" : "No Feedbacks"}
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
