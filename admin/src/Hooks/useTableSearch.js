import { useState } from "react";

function getNestedValue(obj, path) {
  if (typeof path !== "string") return undefined;

  return path.split(".").reduce((acc, key) => {
    return acc && acc[key] !== undefined ? acc[key] : undefined;
  }, obj);
}

export default function useTableSearch(initialData = [], searchFields = []) {
  const [searchTerm, setSearchTerm] = useState("");

  const filteredData = initialData.filter((item) => {
    if (!searchTerm) return true;

    const term = searchTerm.toLowerCase();

    return searchFields.some((field) => {
       const fieldValue = getNestedValue(item, field);

      if (typeof fieldValue === "string") {
        return fieldValue.toLowerCase().includes(term);
      }

      if (Array.isArray(fieldValue)) {
        return fieldValue.some((subItem) => {
          if (subItem?.category?.name) {
            return subItem.category.name.toLowerCase().includes(term);
          }

          return Object.values(subItem).some((val) =>
            typeof val === "string" && val.toLowerCase().includes(term)
          );
        });
      }

      return false;
    });
  });

  return { searchTerm, setSearchTerm, filteredData };
}
