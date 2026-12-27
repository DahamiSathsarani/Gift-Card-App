import React, { useCallback, useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import NormalBackground from "../../Components/Menu Compnents/NormalBackground";
import { get_all_complaints } from "../../Api/ComplaintAPI";
import ComplaintsTable from "../../Components/Tables/ComplaintsTable";

export default function ComplaintsPage({ userRole }) {
  const [complaintsData, setComplaintsData] = useState([]);

  const fetchComplaintsDetails = useCallback(async () => {
    try {
      const response = await get_all_complaints();
      console.log("Complaints", response.data);

      if (response.status === 200) {
        setComplaintsData(response.data);

      }
    } catch (error) {
      console.error("Error fetching giftcard details:", error);
    }
  }, []);

  useEffect(() => {
    fetchComplaintsDetails();
  }, [fetchComplaintsDetails, userRole]);

  return (
    <div>
      <NormalBackground
        title="All Complaints"
        componentName={ComplaintsTable}
        data={complaintsData}
        userRole={userRole}
      />
    </div>
  );
}
