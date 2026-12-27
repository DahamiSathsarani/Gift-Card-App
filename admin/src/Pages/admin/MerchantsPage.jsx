import { useCallback, useEffect, useState } from "react";
import { getMerchants } from "../../Api/MerchantAPI";
import { useParams } from "react-router-dom";
import NormalBackground from "../../Components/Menu Compnents/NormalBackground";
import MerchantTable from "../../Components/Tables/MerchantTable";

export default function MerchantsDashboard({ userRole }) {
  const { merchant_id } = useParams();
  const [merchantsData, setMerchantsData] = useState([]);

  const fetchMerchantDetails = useCallback(async () => {
    try {
      const response = await getMerchants();
      console.log("Merchant", response.data);

      if (response.status === 200) {
        setMerchantsData(response.data);
      }
    } catch (error) {
      console.log("Error fetching Merchant details:", error);
    }
  }, [merchant_id]);

  useEffect(() => {
    fetchMerchantDetails();
  }, [fetchMerchantDetails, userRole]);
  return (
    <div>
      <NormalBackground
        title="All Merchants"
        componentName={MerchantTable}
        data={merchantsData}
        userRole={userRole}
      />
    </div>
  );
}
