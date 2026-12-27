import React, { useCallback, useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import NormalBackground from "../../Components/Menu Compnents/NormalBackground";
import { get_all_feedbacks } from "../../Api/CustomerAPI";
import FeedbacksTable from "../../Components/Tables/FeedbacksTable";

export default function FeedbackPage({ userRole }) {
  const [feedbackData, setFeedbackData] = useState([]);

  const fetchFeedbackDetails = useCallback(async () => {
    try {
      const response = await get_all_feedbacks();
      console.log("Feedback", response.data);

      if (response.status === 200) {
        setFeedbackData(response.data);

      }
    } catch (error) {
      console.error("Error fetching giftcard details:", error);
    }
  }, []);

  useEffect(() => {
    fetchFeedbackDetails();
  }, [fetchFeedbackDetails, userRole]);

  return (
    <div>
      <NormalBackground
        title="All Feedbacks"
        componentName={FeedbacksTable}
        data={feedbackData}
        userRole={userRole}
      />
    </div>
  );
}
