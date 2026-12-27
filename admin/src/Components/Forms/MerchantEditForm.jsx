import React, { useEffect, useState } from "react";
import { toast } from "react-toastify";
import { create_merchant, update_merchant } from "../../Api/MerchantAPI";
import "react-toastify/dist/ReactToastify.css";
import { useNavigate } from "react-router-dom";
import FileField from "../Common/FileField";
import InputField from "../Common/InputField";
import SelectField from "../Common/SelectField";

const MerchantEditForm = ({
  data = {},
  type = "create",
  userRole,
  onSuccess,
}) => {
  const navigate = useNavigate();

  const [form, setForm] = useState({
    name: "",
    brc_number: "",
    contact_number: "",
    country: "",
    district: "",
    city: "",
    email: "",
    password: "",
    bank_name: "",
    acc_number: "",
    acc_owner: "",
    branch: "",
    branch_code: "",
    logo: null,
    image: null,
    merchantCategories: [],
    acc_type: "",
    bank_branch: "",
    status: "active",
    categories: [],
    valid_period_type: "months",
    valid_period_value: "",
  });

  useEffect(() => {
    if (type === "update" && data?.id) {
      setForm((prevForm) => ({
        ...prevForm,
        ...data,
        categories: data.categories || [],
        merchantCategories: data.merchantCategories || [],
        logo: null,
        image: null,
        password: "",
      }));
    }
  }, [data, type]);

  const handleChange = (e) => {
    const { name, value } = e.target;
    setForm((prev) => ({
      ...prev,
      [name]: value,
    }));
  };

  const handleFileChange = (e) => {
    const { name, files } = e.target;
    if (files.length > 0) {
      setForm((prev) => ({
        ...prev,
        [name]: files[0],
      }));
    }
  };

  const handleCategoryChange = (e) => {
    const selectedValues = Array.from(
      e.target.selectedOptions,
      (opt) => opt.value
    );
    setForm((prev) => ({
      ...prev,
      categories: selectedValues,
    }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();

    const formData = new FormData();

    for (let key in form) {
      const value = form[key];

      if (value !== null && value !== undefined && value !== "") {
        if (key === "logo" || key === "image") {
          formData.append(key, value); // only append if file exists
        } else if (key === "categories") {
          // ✅ Convert array to JSON string
          formData.append("categories", JSON.stringify(value));
        } else if (key === "merchantCategories") {
          // Optional: pass as JSON string if your backend expects it
          formData.append("merchantCategories", JSON.stringify(value));
        } else if (key === "valid_period_value") {
          // ✅ Ensure it's a number
          formData.append("valid_period_value", Number(value));
        } else if (key === "password" && type === "update") {
          // ✅ Skip password if it's update and empty
          continue;
        } else {
          formData.append(key, value);
        }
      }
    }

    try {
      if (type === "create") {
        await create_merchant(formData);
        toast.success("Merchant created successfully!");
        setForm({ ...form, password: "", logo: null, image: null }); // optional reset
      } else {
        await update_merchant(data.id, formData);
        toast.success("Merchant updated successfully!");
      }

      if (onSuccess) onSuccess();
      navigate("/superadmin/merchants");
    } catch (error) {
      const msg = error?.response?.data?.message;
      if (Array.isArray(msg)) {
        msg.forEach((m) => toast.error(m));
      } else {
        toast.error(
          msg || "An error occurred. Please check the form and try again."
        );
      }
    }
  };

  return (
    <form
      className="flex flex-col gap-8"
      onSubmit={handleSubmit}
      encType="multipart/form-data"
    >
      {/* Basic Details */}
      <div className="p-6 border rounded-lg shadow-md">
        <h2 className="text-lg font-semibold mb-4">Basic Details</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <InputField
            label="Company Name"
            name="name"
            value={form.name}
            onChange={handleChange}
            required
          />
          <InputField
            label="BRC Number"
            name="brc_number"
            value={form.brc_number}
            onChange={handleChange}
          />
          <InputField
            label="Contact Number"
            name="contact_number"
            value={form.contact_number}
            onChange={handleChange}
          />
          <InputField
            label="Country"
            name="country"
            value={form.country}
            onChange={handleChange}
          />
          <InputField
            label="District"
            name="district"
            value={form.district}
            onChange={handleChange}
          />
          <InputField
            label="City"
            name="city"
            value={form.city}
            onChange={handleChange}
          />
          <SelectField
            label="Status"
            name="status"
            value={form.status}
            onChange={handleChange}
            required
            options={["active", "inactive"]}
          />
          <SelectField
            label="Valid Period Type"
            name="valid_period_type"
            value={form.valid_period_type}
            onChange={handleChange}
            required
            options={["days", "months", "years"]}
          />
          <inputField
            label="Valid Period Value"
            name="valid_period_value"
            type="number"
            value={form.valid_period_value}
            onChange={handleChange}
            required
          />
        </div>
      </div>

      {/* Brand Details */}
      <div className="p-6 border rounded-lg shadow-md">
        <h2 className="text-lg font-semibold mb-4">Brand Details</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <FileField
            label="Brand Logo"
            name="logo"
            onChange={handleFileChange}
            preview={data.logo}
          />
          <FileField
            label="Shop Banner"
            name="image"
            onChange={handleFileChange}
            preview={data.image}
          />
        </div>
      </div>

      {/* Categories */}
      <div className="p-6 border rounded-lg shadow-md">
        <h2 className="text-lg font-semibold mb-4">Category / Branches</h2>
        <InputField
          label="Branch"
          name="branch"
          value={form.branch}
          onChange={handleChange}
        />
        <div>
          <label className="block mb-1 font-medium">Categories</label>
          <select
            name="categories"
            multiple
            value={form.categories}
            onChange={handleCategoryChange}
            className="w-full border rounded px-3 py-2"
          >
            <option value="fashion">Fashion</option>
            <option value="electronics">Electronics</option>
            <option value="grocery">Grocery</option>
          </select>
        </div>
      </div>

      {/* Account Details */}
      <div className="p-6 border rounded-lg shadow-md">
        <h2 className="text-lg font-semibold mb-4">User Account Details</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <InputField
            label="Email"
            type="email"
            name="email"
            value={form.email}
            onChange={handleChange}
          />
          {type === "create" && (
            <InputField
              label="Password"
              type="password"
              name="password"
              value={form.password}
              onChange={handleChange}
            />
          )}
        </div>
      </div>

      {/* Bank Details */}
      <div className="p-6 border rounded-lg shadow-md">
        <h2 className="text-lg font-semibold mb-4">Bank Details</h2>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <InputField
            label="Bank Name"
            name="bank_name"
            value={form.bank_name}
            onChange={handleChange}
          />
          <InputField
            label="Account Number"
            name="acc_number"
            value={form.acc_number}
            onChange={handleChange}
          />
          <InputField
            label="Account Holder Name"
            name="acc_owner"
            value={form.acc_owner}
            onChange={handleChange}
          />
          <InputField
            label="Bank Branch"
            name="bank_branch"
            value={form.bank_branch}
            onChange={handleChange}
            required
          />
          <InputField
            label="Branch Code"
            name="branch_code"
            value={form.branch_code}
            onChange={handleChange}
          />
          <InputField
            label="Account Type"
            name="acc_type"
            value={form.acc_type}
            onChange={handleChange}
            required
          />
        </div>
      </div>

      {/* Submit Buttons */}
      <div className="flex justify-end gap-4">
        <button
          type="button"
          className="px-4 py-2 bg-gray-200 text-gray-700 rounded hover:bg-gray-300"
          onClick={() => navigate("/superadmin/merchants")}
        >
          Cancel
        </button>
        <button
          type="submit"
          className="px-4 py-2 bg-blue-600 text-white rounded hover:bg-blue-700"
        >
          {type === "create" ? "Create Merchant" : "Update Merchant"}
        </button>
      </div>
    </form>
  );
};

export default MerchantEditForm;
