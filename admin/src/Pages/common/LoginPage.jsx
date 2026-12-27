import { useState } from "react";
import { user_login, generateOtp } from "../../Api/UserAPI";
import { useNavigate } from "react-router-dom";
import { Images } from "../../assets/Images/images";
import { FiEye } from "react-icons/fi";

export default function LoginPage() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError("");
    try {
      const formData = { email, password };
      
      const res = await user_login(formData);
      if (res.status === 201) {
        const response = await generateOtp({ email }); 
        if (response.status === 201) {
          navigate("/enter-otp", { state: { email, token: res.data.access_token, } });
        } else {
          setError("Failed to send OTP");
        }
      }
    } catch (err) {
      console.error(err);
      setError(err.response?.data?.message || "Login failed");
    }
  };

  return (
    <div className="min-h-screen flex bg-primary-gradient">
      <div className="w-[60%] bg-transparent text-white p-16 pl-32 flex flex-col justify-center">
        <div className="text-6xl mb-6">
          <img src={Images.LogoWhite} alt="Gift Icon" className="w-20 h-20" />
        </div>
        <h1 className="text-4xl font-bold mb-4">Welcome to YALOO</h1>
        <p className="text-sm max-w-md leading-relaxed">
          Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry’s standard dummy text ever since the 1500s, when an unknown printer...
        </p>
        <div className="text-xs pt-32">
          <p>Powered by,</p>
          <p className="font-semibold mt-1 tracking-widest">CIRCLEBOXES</p>
          <p className="text-[10px] mt-0.5">THE SHAPES OF THE FUTURE</p>
        </div>
      </div>

      <div className="w-[40%] bg-white flex items-center justify-center p-10 rounded-l-[8%]">
        <div className="w-full max-w-sm">
          <h2 className="text-2xl font-bold mb-2">Log in</h2>
          <p className="text-sm text-gray-600 mb-6">
            Lorem Ipsum is simply dummy text of the printing and typesetting
          </p>
          <form onSubmit={handleSubmit}>
            <div className="mb-4">
              <input
                type="email"
                className={`w-full border px-3 py-2 rounded-xl ${
                  !email ? "border-red-500" : "border-gray-300"
                }`}
                placeholder="Email Address"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
              />
              {!email && (
                <p className="text-red-500 text-xs mt-1">Email is required*</p>
              )}
            </div>

            <div className="mb-4 relative">
              <input
                type="password"
                className="w-full border border-gray-300 px-3 py-2 rounded-xl"
                placeholder="Password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
              />
              <span className="absolute right-3 top-2.5 cursor-pointer">
                <FiEye size={20} />
              </span>
            </div>

            {error && <p className="text-red-500 text-sm mb-4">{error}</p>}

            <button
              type="submit"
              className="w-full bg-black text-white py-2 rounded hover:opacity-90"
            >
              Login
            </button>
          </form>
          <div className="text-sm mt-4 text-center">
            <a href className="text-black hover:underline">
              Forgot Password?
            </a>
          </div>
        </div>
      </div>
    </div>
  );
}
