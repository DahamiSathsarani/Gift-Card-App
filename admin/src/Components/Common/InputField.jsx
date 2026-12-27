import React from 'react'

const inputField = ({
    label,
    name,
    value,
    onChange,
    required = false,
    type = "text",
  }) => (
    <div>
      <label>{label}</label>
      <input
        type={type}
        name={name}
        value={value}
        onChange={onChange}
        required={required}
        className="w-full border rounded px-3 py-2"
      />
    </div>
  );

export default inputField;