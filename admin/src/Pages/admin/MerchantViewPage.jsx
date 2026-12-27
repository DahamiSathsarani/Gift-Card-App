import React, { useCallback, useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import NormalBackground from "../../Components/Menu Compnents/NormalBackground";
import { getMerchant } from "../../Api/MerchantAPI";
import MerchantViewForm from "../../Components/Forms/MerchantViewForm";

export default function GiftcardViewPage({ userRole }) {
  const { id } = useParams();
  const [merchantData, setMerchantData] = useState([]);

  const fetchMerchantData = useCallback(async () => {
    try {
      const response = await getMerchant(id);
      console.log("Merchant", response.data);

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

  return (
    <div>
      <NormalBackground
        title=""
        componentName={MerchantViewForm}
        data={merchantData}
        userRole={userRole}
      />
    </div>
  );
}
