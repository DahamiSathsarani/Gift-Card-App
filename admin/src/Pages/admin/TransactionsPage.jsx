import React, { useCallback, useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import NormalBackground from "../../Components/Menu Compnents/NormalBackground";
import TransactionsTable from "../../Components/Tables/TransactionsTable";
import { get_all_transactions } from "../../Api/TransactionAPI";

export default function TransactionsPage({ userRole }) {
  const { customer_id } = useParams();
  const [transactionsData, setTransactionsData] = useState([]);

  const fetchTransactionsDetails = useCallback(async () => {
    try {
      const response = await get_all_transactions();
      console.log("Payments", response.data);

      if (response.status === 200) {
        setTransactionsData(response.data);

      }
    } catch (error) {
      console.error("Error fetching giftcard details:", error);
    }
  }, [customer_id]);

  useEffect(() => {
    fetchTransactionsDetails();
  }, [fetchTransactionsDetails, userRole]);

  return (
    <div>
      <NormalBackground
        title="All Transactions"
        componentName={TransactionsTable}
        data={transactionsData}
        userRole={userRole}
      />
    </div>
  );
}
