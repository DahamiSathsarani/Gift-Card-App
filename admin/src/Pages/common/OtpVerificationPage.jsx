import { useState, useRef, useEffect } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import { Images } from "../../assets/Images/images";
import { verifyOtp, generateOtp } from "../../Api/UserAPI";
import { toast } from "react-toastify";

export default function OtpVerificationPage() {
  const [otp, setOtp] = useState(new Array(6).fill(""));
  const inputsRef = useRef([]);
  const [error, setError] = useState("");
  const [timer, setTimer] = useState(60); 
  const [resendLoading, setResendLoading] = useState(false);

  const navigate = useNavigate();
  const location = useLocation();
  const email = location.state?.email;

  useEffect(() => {
    if (timer === 0) return;

    const interval = setInterval(() => {
      setTimer((prev) => prev - 1);
    }, 1000);

    return () => clearInterval(interval);
  }, [timer]);

  const handleChange = async (element, index) => {
    if (!/^[0-9]$/.test(element.value) && element.value !== "") return;

    const newOtp = [...otp];
    newOtp[index] = element.value;
    setOtp(newOtp);

    if (element.value !== "" && index < 5) {
      inputsRef.current[index + 1].focus();
    }

    if (index === 5 && element.value !== "") {
      const otpCode = newOtp.join("");
      try {
        const res = await verifyOtp({ email, otp: otpCode });
        console.log("message", res);
        if (res.status === 201) {
          localStorage.setItem("auth-token", res.data.access_token);
          toast.success("OTP verified successfully!");
          navigate("/superadmin/dashboard");
        } else {
          toast.error(res);
        }
      } catch (err) {
        toast.error(err.response?.data?.message);
      }
    }
  };

  const handleKeyDown = (e, index) => {
    if (e.key === "Backspace" && otp[index] === "" && index > 0) {
      inputsRef.current[index - 1].focus();
    }
  };

  const handleResendOtp = async () => {
    setError("");
    setResendLoading(true);
    try {
      await generateOtp({ email });
      setTimer(60); 
    } catch (err) {
      setError(err.response?.data?.message || "Failed to resend OTP");
    }
    setResendLoading(false);
  };

  return (
    <div className="min-h-screen flex bg-primary-gradient">
      <div className="w-[60%] bg-transparent text-white p-16 pl-32 flex flex-col justify-center">
        <div className="text-6xl mb-6">
          <img src={Images.LogoWhite} alt="Logo" className="w-20 h-20" />
        </div>
        <h1 className="text-4xl font-bold mb-4">Welcome to YALOO</h1>
        <p className="text-sm max-w-md leading-relaxed">
          Lorem Ipsum is simply dummy text of the printing and typesetting industry...
        </p>
        <div className="text-xs pt-32">
          <p>Powered by,</p>
          <p className="font-semibold mt-1 tracking-widest">CIRCLEBOXES</p>
          <p className="text-[10px] mt-0.5">THE SHAPES OF THE FUTURE</p>
        </div>
      </div>

      <div className="w-[40%] bg-white flex flex-col items-center justify-center p-10 rounded-l-[8%]">
        <h2 className="text-2xl font-semibold mb-4">Enter OTP</h2>
        <p className="text-sm text-gray-500 mb-2">We sent a code to <strong>{email}</strong></p>

        <div className="flex space-x-3 mb-4">
          {otp.map((value, index) => (
            <input
              key={index}
              type="text"
              maxLength="1"
              value={value}
              onChange={(e) => handleChange(e.target, index)}
              onKeyDown={(e) => handleKeyDown(e, index)}
              ref={(el) => (inputsRef.current[index] = el)}
              className="w-12 h-12 text-center text-xl border border-gray-300 rounded focus:outline-none focus:border-blue-500"
            />
          ))}
        </div>

        {error && <p className="text-red-500 text-sm">{error}</p>}

        <button
          onClick={handleResendOtp}
          disabled={timer > 0 || resendLoading}
          className={`mt-4 px-6 py-2 rounded ${
            timer > 0 || resendLoading
              ? "bg-gray-300 cursor-not-allowed"
              : "bg-primary-gradient hover:bg-blue-700 text-white"
          }`}
        >
          {resendLoading
            ? "Resending..."
            : timer > 0
            ? `Resend OTP in ${timer}s`
            : "Resend OTP"}
        </button>
      </div>
    </div>
  );
}
