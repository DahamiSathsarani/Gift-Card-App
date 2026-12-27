import React, { useCallback, useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import NormalBackground from "../../Components/Menu Compnents/NormalBackground";
import GiftcardsTable from "../../Components/Tables/GiftcardsTable";
import { get_all_giftcards } from "../../Api/GiftcardAPI";

export default function GiftcardsPage({ userRole }) {
  const { customer_id } = useParams();
  const [giftcardsData, setGiftcardsData] = useState([]);

  const fetchGiftcardsDetails = useCallback(async () => {
    try {
      const response = await get_all_giftcards();
      console.log("Giftcards", response.data);

      if (response.status === 200) {
        setGiftcardsData(response.data);

      }
    } catch (error) {
      console.error("Error fetching giftcard details:", error);
    }
  }, [customer_id]);

  useEffect(() => {
    fetchGiftcardsDetails();
  }, [fetchGiftcardsDetails, userRole]);

  return (
    <div>
      <NormalBackground
        title="All Giftcards"
        componentName={GiftcardsTable}
        data={giftcardsData}
        userRole={userRole}
      />
    </div>
  );
}
