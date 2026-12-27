import React, { useCallback, useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import NormalBackground from "../../Components/Menu Compnents/NormalBackground";
import { get_one_giftcard } from "../../Api/GiftcardAPI";
import GiftCardViewForm from "../../Components/Forms/GiftcardViewForm";

export default function GiftcardViewPage({ userRole }) {
  const { id } = useParams();
  const [giftcardData, setGiftcardData] = useState([]);

  const fetchGiftcardDetails = useCallback(async () => {
    try {
      const response = await get_one_giftcard(id);
      console.log("Giftcard", response.data);

      if (response.status === 200) {
        setGiftcardData(response.data);

      }
    } catch (error) {
      console.error("Error fetching giftcard details:", error);
    }
  }, [id]);

  useEffect(() => {
    fetchGiftcardDetails();
  }, [fetchGiftcardDetails, userRole]);

  return (
    <div>
      <NormalBackground
        title="Giftcard Details"
        componentName={GiftCardViewForm}
        data={giftcardData}
        userRole={userRole}
      />
    </div>
  );
}
