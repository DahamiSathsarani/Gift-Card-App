import { useState } from "react";
import QRCode from "react-qr-code";

const GiftCardViewForm = ({ data }) => {
  const formatDateTime = (date) => new Date(date).toLocaleString();
  const [showPopup, setShowPopup] = useState(false);

  const receiver = data?.receiver || {};
  const sender = data?.sender || {};
  const category_design = data?.category_design || {};
  const merchant = data?.merchant || {};

  return (
    <div className="p-2">
        <div className="mb-4">
            <h1 className="text-2xl font-bold">{merchant.name} – LKR {data.amount}</h1>
            <p className="text-gray-500">Created By : {sender.first_name} {sender.last_name}</p>
            <div className="border-b mt-5 mb-2">
                <span className="text-blue-500 border-b-2 border-blue-500 pb-1 inline-block">Details</span>
            </div>
        </div>

        <div className="flex flex-col md:flex-row gap-6 bg-white p-4 rounded-lg shadow-md mb-10">
            <div className="w-full md:w-[30%] relative h-48 rounded-lg overflow-hidden">
                <img
                src={category_design.design}
                alt="Design"
                className="w-full h-full object-cover"
                />

                <div className="absolute inset-0 bg-black bg-opacity-30"></div>

                <div className="absolute inset-0 flex flex-col items-center justify-end text-white px-2 text-center">
                <h2 className="text-2xl font-bold drop-shadow-sm">LKR {data.amount}/=</h2>
                {/* <p className="text-sm drop-shadow-sm"> {data.expire_date} </p> */}
                </div>
            </div>

            <div className="w-full md:w-[70%] bg-white rounded-lg border p-4 pl-8 shadow flex flex-col justify-between">
                <div className="space-y-2">
                    <p> <strong>Expire Date:</strong> <span className="text-gray-500 ml-4">{formatDateTime(data.expire_date) || ''}</span> </p>
                    <p> <strong>Creator:</strong> <span className="text-gray-500 ml-4">{sender.mobile_number} - {sender.first_name} {sender.last_name}</span> </p>
                    <p> <strong>Merchant:</strong> <span className="text-gray-500 ml-4">{merchant.name}</span> </p>
                </div>

                <div className="flex justify-end gap-4 mt-4">
                    <button className="bg-gray-500 text-white px-4 py-1 rounded">Hold QR</button>
                    <button className="bg-primary-gradient text-white px-4 py-1 rounded"  onClick={() => setShowPopup(true)}>View QR</button>
                    <button className="bg-secondary-gradient text-white px-4 py-1 rounded">Delete Giftcard</button>
                </div>
            </div>
        </div>

        <div className="w-full flex flex-col md:flex-row gap-10 mb-10">
            <div className="w-[50%] bg-white rounded-xl shadow-md borde-solid border-1 overflow-hidden">
                <div className="bg-primary-gradient-opacity px-4 py-2">
                    <h2 className="text-md font-semibold text-gray-700">Creater Details</h2>
                </div>
                <div className="p-4 flex flex-col justify-between flex-grow">
                    <div className="space-y-2">
                        <p><strong>Mobile Number:</strong> {sender.mobile_number} </p>
                        <p><strong>Name:</strong> {sender.first_name} {sender.last_name} </p>
                        <p><strong>Email:</strong> {sender.email}</p>
                        <p>
                            <strong>Status:</strong>{' '}
                            <span
                            className={`inline-block px-3 py-1 rounded text-sm ${
                                sender.status === 'ACTIVE' ? 'bg-green-100 text-green-500' : 'bg-gray-100 text-gray-500'
                            }`}
                            >
                            {sender.status}
                            </span>
                        </p>
                    </div>
                    <div className="mt-4 text-right">
                        <button className="bg-primary-gradient text-white px-4 py-1 rounded">View More</button>
                    </div>
                </div>
            </div>

            <div className="w-[50%] bg-white rounded-lg shadow-md overflow-hidden">
                <div className="bg-primary-gradient-opacity px-4 py-2">
                    <h2 className="text-md font-semibold text-gray-700">Receiver Details</h2>
                </div>
                <div className="p-4 flex flex-col justify-between flex-grow">
                    <div className="space-y-2">
                        <p><strong>App user or not:</strong> {receiver? 'Yes' : 'No'}</p>
                        <p><strong>Mobile Number:</strong> {data.receiver_mobile || '+94 4 345 345'}</p>
                        <p><strong>Name:</strong> {receiver? `${receiver.first_name} ${receiver.last_name}` : 'Unknown'}</p>
                    </div>
                    <div className="mt-4 text-right">
                        <button className="bg-primary-gradient text-white px-4 py-1 rounded">View More</button>
                    </div>
                </div>
            </div>
        </div>

        <div className=" bg-white rounded-lg shadow-md overflow-hidden">
            <div className="bg-primary-gradient-opacity px-4 py-2">
                <h2 className="text-md font-semibold text-gray-700">Merchant Details</h2>
            </div>
            <div className="p-4 flex flex-col justify-between flex-grow">
                <div className="space-y-2">
                    <p><strong>BRC Number:</strong> {merchant.brc_number}</p>
                    <p><strong>Merchant Name:</strong> {merchant.name}</p>
                    <p><strong>Contact Number:</strong> {merchant.contact_number}</p>
                </div>
                <div className="mt-4 text-right">
                    <button className="bg-primary-gradient text-white px-4 py-1 rounded">View More</button>
                </div>
            </div>
        </div>

        {showPopup && (
            <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 backdrop-blur-sm">
                <div className="bg-white w-full max-w-sm rounded-2xl p-6 sm:p-8 shadow-2xl transform transition-all duration-300 animate-fade-in">
                    <div className="flex justify-between items-center mb-6">
                        <h2 className="text-2xl font-semibold text-gray-800">QR Code</h2>
                        <button
                            onClick={() => setShowPopup(false)}
                            className="text-gray-500 hover:text-red-500 transition"
                        >
                            ✕
                        </button>
                    </div>
                    
                    <div className="flex items-center justify-center">
                        <QRCode value={data?.qr_code || 'No data'} size={200} />
                    </div>

                </div>
            </div>
        )}
        
    </div>
  );
};

export default GiftCardViewForm;
