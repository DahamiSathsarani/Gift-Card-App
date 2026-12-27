import { useState, useEffect } from "react";

let globalLoading = false;
let listeners = [];

export const setGlobalLoading = (state) => {
  globalLoading = state;
  listeners.forEach((listener) => listener(globalLoading));
};

export const useLoading = () => {
  const [loading, setLoading] = useState(globalLoading);

  useEffect(() => {
    const updateState = (newState) => setLoading(newState);
    listeners.push(updateState);

    return () => {
      listeners = listeners.filter((listener) => listener !== updateState);
    };
  }, []);

  return loading;
};
