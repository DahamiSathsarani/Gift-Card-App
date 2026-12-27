const MerchantViewForm = ({ data }) => {

  return (
    <div className="flex flex-col p-4 space-y-8">
      <div className="flex gap-4 justify-start items-center">
        <div>
          <img className="h-12 w-12 rounded-full" src={data.logo} alt="" />
        </div>
        <div className="flex flex-col gap-2">
          <span className="text-3xl">{data.name}</span>
          <span className="text-sm">
            BRC Number{" "}
            <span className="bg-gray-300 p-1 rounded-xl">
              {data.brc_number}
            </span>
          </span>
        </div>
      </div>

      <div className="p-8 flex flex-col border border-black-200 gap-8 rounded-lg shadow-lg">
        <div className="flex gap-8">
          <div className=" flex flex-col gap-4 w-[35%] rounded-lg shadow-md">
            <div className="bg-primary-gradient-opacity pl-4 py-2 rounded-t-lg">
              Basic Details
            </div>
            <div className="pl-4">
              <p>Company Name</p>
              <p className="text-gray-400">{data.name ? data.name : "---"}</p>
            </div>
            <div className="pl-4">
              <p>Contact Number</p>
              <p className="text-gray-400">
                {data.contact_number ? data.contact_number : "---"}
              </p>
            </div>
            <div className="pl-4">
              <p>Country</p>
              <p className="text-gray-400">
                {data.country ? data.country : "---"}
              </p>
            </div>
            <div className="pl-4">
              <p>District</p>
              <p className="text-gray-400">
                {data.district ? data.district : "---"}
              </p>
            </div>
            <div className="pl-4">
              <p>City</p>
              <p className="text-gray-400">{data.city ? data.city : "---"}</p>
            </div>
            <div className="pl-4 pb-4">
              <p>BRC Number</p>
              <p className="text-gray-400">
                {data.brc_number ? data.brc_number : "---"}
              </p>
            </div>
          </div>

          <div className="h-fit flex flex-col gap-4 w-[65%] rounded-lg shadow-md">
            <div className="bg-primary-gradient-opacity pl-4 py-2 rounded-t-lg">
              Brand Details
            </div>
            <div className="pl-4">
              <p>Brand Name</p>
              <p className="text-gray-400">{data.name}</p>
            </div>
            <div className="flex gap-8 pl-4 pb-4">
              <div>
                <p>Brand Logo</p>
                <img className="h-24" src={data.logo} alt="Main image" />
              </div>
              <div>
                <p>Shop Banner</p>
                <img className="h-24" src={data.image} alt="Logo" />
              </div>
            </div>
          </div>
        </div>

        <div className="h-fit flex flex-col gap-4 w-[100%] rounded-lg shadow-md">
          <div className="bg-primary-gradient-opacity pl-4 py-2 rounded-t-lg">
            Category / Key Word - Branches
          </div>
          <div className="pl-4">
            <p>Category(s)</p>
            <div className="flex gap-2">
              {Array.isArray(data.merchantCategories) &&
              data.merchantCategories.length > 0 ? (
                data.merchantCategories.map((item, index) => (
                  <p className="text-gray-400" key={index}>
                    {item.category?.name || "---"}
                  </p>
                ))
              ) : (
                <p className="text-gray-400">---</p>
              )}
            </div>
          </div>
          <div className="pl-4">
            <p>Key Word(s)</p>
          </div>
          <div className="pl-4 pb-4">
            <p>Branch(s)</p>
            <p className="text-gray-400">{data.branch}</p>
          </div>
        </div>
      </div>

      <div className="p-8 flex flex-col border border-black-200 gap-8 rounded-lg shadow-lg">
        <div className="flex gap-8">
          <div className=" flex flex-col gap-4 w-[100%] rounded-lg shadow-md">
            <div className="bg-primary-gradient-opacity pl-4 py-2 rounded-t-lg">
              User Account Details
            </div>
            <div className="pl-4">
              <p>BRC Number</p>
              <p className="text-gray-400">
                {data.brc_number ? data.brc_number : "---"}
              </p>
            </div>
            <div className="pl-4">
              <p>Email Address</p>
              <p className="text-gray-400">{data.email ? data.email : "---"}</p>
            </div>
            <div className="pl-4 pb-4">
              <p>Password</p>
              <div className="flex gap-4">
                <input
                  type="text"
                  value="***************"
                  className="bg-white border border-gray-300 rounded-lg p-2 w-[50%] text-gray-400"
                />
                <button className="bg-blue-600 p-4 rounded-lg h-10 flex justify-center items-center text-white text-sm">
                  Change Password
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      <div className="p-8 flex flex-col border border-black-200 gap-8 rounded-lg shadow-lg">
        <div className="flex gap-8">
          <div className=" flex flex-col gap-4 w-[100%] rounded-lg shadow-md">
            <div className="bg-primary-gradient-opacity pl-4 py-2 rounded-t-lg">
              Bank Details
            </div>
            <div className="pl-4">
              <p>Bank Name</p>
              <p className="text-gray-400">
                {data.bank_name ? data.bank_name : "---"}
              </p>
            </div>
            <div className="pl-4">
              <p>Account Number </p>
              <p className="text-gray-400">
                {data.acc_number ? data.acc_number : "---"}
              </p>
            </div>
            <div className="pl-4">
              <p>Account Holder Name </p>
              <p className="text-gray-400">
                {data.acc_owner ? data.acc_owner : "---"}
              </p>
            </div>
            <div className="pl-4">
              <p>Branch</p>
              <p className="text-gray-400">
                {data.branch ? data.branch : "---"}
              </p>
            </div>
            <div className="pl-4">
              <p>Branch Code</p>
              <p className="text-gray-400">
                {data.branch_code ? data.branch_code : "---"}
              </p>
            </div>
          </div>
        </div>
      </div>

      <div className="p-8 flex flex-col border border-black-200 gap-8 rounded-lg shadow-lg">
        <div className="flex gap-8">
          <div className=" flex flex-col gap-4 w-[100%] rounded-lg shadow-md">
            <div className="bg-primary-gradient-opacity pl-4 py-2 rounded-t-lg">
              Remove or Renew Merchant
            </div>
            <div className="flex justify-between px-8 py-4">
              <div className="flex flex-col items-start">
                <p className="text-sm text-gray-400 pb-2">
                  Disable this account and remove this merchant from app.
                </p>
                <button className="border border-red-600 rounded-lg text-red-600 px-4 py-2 text-sm hover:bg-red-600 hover:text-white hover:duration-500">
                  Disable Account
                </button>
              </div>
              <div className="items-start">
                <p className="text-sm text-gray-400">
                  Renew or Extend Agreement
                </p>
                <div className="flex gap-4 py-2">
                  <button className="border border-green-600 rounded-lg text-green-600 px-4 py-2 text-sm hover:bg-green-600 hover:text-white hover:duration-500">
                    Extend Account
                  </button>
                  <button className="border border-gray-400 rounded-lg text-gray-400 px-4 py-2 text-sm">
                    Renew Account
                  </button>
                </div>
                <div className="flex gap-4 text-sm pt-6">
                  <p>Agreement Period - {}</p>
                  <p>Remaining Time - {}</p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default MerchantViewForm;
