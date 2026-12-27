import React, { useCallback, useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import NormalBackground from "../../Components/Menu Compnents/NormalBackground";
import GiftcardCategoriesTable from "../../Components/Tables/GiftcardCategoriesTable";
import { get_all_giftcard_categories } from "../../Api/GiftcardAPI";

export default function GiftcardCategoriesPage({ userRole }) {
  const { customer_id } = useParams();
  const [giftcardCategoriesData, setGiftcardCategoriesData] = useState([]);

  const fetchGiftcardCategoriesDetails = useCallback(async () => {
    try {
      const response = await get_all_giftcard_categories();
      console.log("Giftcards", response.data);

      if (response.status === 200) {
        setGiftcardCategoriesData(response.data);

      }
    } catch (error) {
      console.error("Error fetching giftcard details:", error);
    }
  }, [customer_id]);

  useEffect(() => {
    fetchGiftcardCategoriesDetails();
  }, [fetchGiftcardCategoriesDetails, userRole]);

  return (
    <div>
      <NormalBackground
        title="All Giftcards"
        componentName={GiftcardCategoriesTable}
        data={giftcardCategoriesData}
        userRole={userRole}
      />
    </div>
  );
}
