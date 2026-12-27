import React, { useCallback, useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import NormalBackground from "../../Components/Menu Compnents/NormalBackground";
import MerchantEditForm from "../../Components/Forms/MerchantEditForm";
import { getMerchant } from "../../Api/MerchantAPI";

export default function MerchantEditPage({ userRole }) {
  const { id } = useParams();
  const [merchantData, setMerchantData] = useState(null);

  const fetchMerchantData = useCallback(async () => {
    if (!id) {
      // Creation mode: use empty data
      setMerchantData({});
      return;
    }
    try {
      const response = await getMerchant(id);
      if (response.status === 200) {
        setMerchantData(response.data);
      }
    } catch (error) {
      console.error("Error fetching merchant details:", error);
    }
  }, [id]);

  useEffect(() => {
    fetchMerchantData();
  }, [fetchMerchantData, userRole]);

  if (merchantData === null) {
    return <div>Loading...</div>;
  }

  return (
    <div>
      <NormalBackground
        title={id ? "Update Merchant" : "Create Merchant"}
        componentName={MerchantEditForm}
        data={merchantData}
        userRole={userRole}
        type={id ? "update" : "create"}
      />
    </div>
  );
}
