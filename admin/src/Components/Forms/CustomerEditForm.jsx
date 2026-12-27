import { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { Images } from "../../assets/Images/images";
import { update_customer } from "../../Api/CustomerAPI";

export default function CustomerEditForm({ data, type }) {
  const isViewMode = type === "view";
  const navigate = useNavigate();

  const [formData, setFormData] = useState({
    mobile_number: "",
    first_name: "",
    last_name: "",
    email: "",
    dob_day: "",
    dob_month: "",
  });

  useEffect(() => {
    if (data) {
      const [month, day] = (data.dob || "").split("-");
      setFormData({
        mobile_number: data.mobile_number || "",
        first_name: data.first_name || "",
        last_name: data.last_name || "",
        email: data.email || "",
        dob_day: day || "",
        dob_month: month || "",
      });
    }
  }, [data]);

  const handleChange = (e) => {
    if (isViewMode) return; 
    const { name, value } = e.target;
    setFormData((prev) => ({ ...prev, [name]: value }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    const dob = `${formData.dob_month}-${formData.dob_day}`;

    const updatedFormData = {
      ...formData,
      dob, 
    };

    delete updatedFormData.dob_day;
    delete updatedFormData.dob_month;

    console.log("formdata", updatedFormData)

    try {
      const response = await update_customer(updatedFormData);
      console.log("Customer", response);

      if (response.status === 200) {
        setFormData({
          ...response.data,
          dob_day: response.data.dob?.split("-")[1] || "",
          dob_month: response.data.dob?.split("-")[0] || "",
        });
        navigate(0);
      }
    } catch (error) {
      console.error("Error updating customer:", error);
    }
  };

  const days = Array.from({ length: 31 }, (_, i) => String(i + 1).padStart(2, "0"));
  const months = [
    { value: "01", label: "January" },
    { value: "02", label: "February" },
    { value: "03", label: "March" },
    { value: "04", label: "April" },
    { value: "05", label: "May" },
    { value: "06", label: "June" },
    { value: "07", label: "July" },
    { value: "08", label: "August" },
    { value: "09", label: "September" },
    { value: "10", label: "October" },
    { value: "11", label: "November" },
    { value: "12", label: "December" },
  ];

  return (
    <div className="w-full mx-auto mt-2 bg-white p-3 rounded shadow flex flex-col sm:flex-row">
         <div className="w-full sm:w-[40%] flex justify-center items-start">
            <img
            src={data.profile_picture || Images.DefaultAvatar}
            alt="Profile"
            className="w-40 h-40 object-cover rounded-full shadow"
            />
        </div>
        <div className="w-full sm:w-[60%]">
            <form onSubmit={handleSubmit} className="space-y-6 w-full">
                <div>
                  <label className="block text-sm font-medium mb-2">First Name</label>
                  <input
                      type="text"
                      name="first_name"
                      value={formData.first_name}
                      onChange={handleChange}
                      disabled={isViewMode}
                      className="w-full border px-5 py-2 rounded-[10px] shadow-md"
                      required
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium mb-2">Last Name</label>
                  <input
                      type="text"
                      name="last_name"
                      value={formData.last_name}
                      onChange={handleChange}
                      disabled={isViewMode}
                      className="w-full border px-5 py-2 rounded-[10px] shadow-md"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium mb-2">Mobile Number</label>
                  <input
                      type="text"
                      name="mobile_number"
                      value={formData.mobile_number}
                      onChange={handleChange}
                      disabled
                      className="w-full border px-5 py-2 rounded-[10px] shadow-md"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium mb-2">Email</label>
                  <input
                      type="email"
                      name="email"
                      value={formData.email}
                      onChange={handleChange}
                      disabled={isViewMode}
                      className="w-full border px-5 py-2 rounded-[10px] shadow-md"
                  />
                </div>

                <div>
                  <label className="block text-sm font-medium mb-2">Date of Birth</label>
                  {isViewMode ? (
                    <div className="flex gap-2">
                      <input
                        type="text"
                        value={formData.dob_day}
                        disabled
                        className="w-1/2 border px-5 py-2 rounded-[10px] shadow-md"
                      />
                      <input
                        type="text"
                        value={months.find(m => m.value === formData.dob_month)?.label || ""}
                        disabled
                        className="w-1/2 border px-5 py-2 rounded-[10px] shadow-md"
                      />
                    </div>
                  ) : (
                    <div className="flex gap-2">
                      <select
                        name="dob_day"
                        value={formData.dob_day}
                        onChange={handleChange}
                        className="w-1/2 border px-5 py-2 rounded-[10px] shadow-md"
                      >
                        <option value="">Day</option>
                        {days.map((day) => (
                          <option key={day} value={day}>{day}</option>
                        ))}
                      </select>
                      <select
                        name="dob_month"
                        value={formData.dob_month}
                        onChange={handleChange}
                        className="w-1/2 border px-5 py-2 rounded-[10px] shadow-md"
                      >
                        <option value="">Month</option>
                        {months.map((month) => (
                          <option key={month.value} value={month.value}>
                            {month.label}
                          </option>
                        ))}
                      </select>
                    </div>
                  )}
                </div>

                {!isViewMode && (
                  <div className="flex justify-end space-x-2">
                    <button
                      type="button"
                      onClick={() => navigate(-1)}
                      className="px-4 py-2 bg-gray-300 hover:bg-gray-400 rounded"
                    >
                      Cancel
                    </button>
                    <button
                      type="submit"
                      className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white rounded"
                    >
                      Save Changes
                    </button>
                  </div>
                )}
            </form>
        </div>
    </div>
  );
}
