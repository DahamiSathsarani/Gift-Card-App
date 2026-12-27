import React, { useCallback, useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import NormalBackground from "../../Components/Menu Compnents/NormalBackground";
import CustomerEditForm from "../../Components/Forms/CustomerEditForm";
import { get_customer } from "../../Api/CustomerAPI";

export default function CustomerEditPage({ userRole }) {
  const { customer_mobile } = useParams();
  const [customerData, setCustomerData] = useState([]);

  const fetchCustomerDetails = useCallback(async () => {
    try {
      const response = await get_customer(customer_mobile);
      console.log("Customer", response.data);

      if (response.status === 200) {
        setCustomerData(response.data);

      }
    } catch (error) {
      console.error("Error fetching customer details:", error);
    }
  }, [customer_mobile]);

  useEffect(() => {
    fetchCustomerDetails();
  }, [fetchCustomerDetails, userRole]);

  return (
    <div>
      <NormalBackground
        title="Update Customer"
        componentName={CustomerEditForm}
        data={customerData}
        userRole={userRole}
        type={"update"}
      />
    </div>
  );
}
