import React from "react";

const fileField = ({ label, name, onChange, preview }) => (
  <div>
    <label>{label}</label>
    <input
      type="file"
      name={name}
      accept="image/*"
      onChange={onChange}
      className="w-full border rounded px-3 py-2"
    />
    {preview && (
      <img src={preview} alt={`${name} preview`} className="h-16 mt-2" />
    )}
  </div>
);

export default fileField;
