import React, { useState, useEffect } from "react";
import { Link, useLocation } from "react-router-dom";
import { MdPeople, MdStore, MdCardGiftcard, MdPayment, MdKeyboardArrowDown, MdReportProblem, MdFeedback } from "react-icons/md";
import {
  FaBars,
  FaHome,
} from "react-icons/fa";
import { Images } from "../../assets/Images/images"

export default function Sidebar({ userType, toggleSidebar }) {
  const [isCollapsed, setIsCollapsed] = useState(false);
  const location = useLocation();
  const [openMenus, setOpenMenus] = useState({});

  const toggleOpen = (path) => {
    setOpenMenus((prev) => ({
      ...prev,
      [path]: !prev[path]
    }));
  };

  useEffect(() => {
    const handleResize = () => {
      if (window.innerWidth < 1280 && !isCollapsed) {
        setIsCollapsed(true);
        toggleSidebar(true);
      } else if (window.innerWidth >= 1280 && isCollapsed) {
        toggleSidebar(!isCollapsed); 
      }
    };

    window.addEventListener("resize", handleResize);
    handleResize();
    return () => window.removeEventListener("resize", handleResize);
  }, [isCollapsed, toggleSidebar]);

  const menuItems = [
    { path: "/superadmin/dashboard", label: "Dashboard", icon: <FaHome />, condition: userType === "superadmin"  },
    { path: "/superadmin/customers", label: "Customers", icon: <MdPeople />, condition: userType === "superadmin" },
    { path: "/superadmin/merchants", label: "Merchants", icon: < MdStore  />, condition: userType === "superadmin" },
    { path: "/superadmin/giftcards", label: "Giftcards", icon: <MdCardGiftcard />, condition: userType === "superadmin" },
    { path: "/superadmin/transactions", label: "Transactions", icon: <MdPayment  />, condition: userType === "superadmin" },
    { path: "/superadmin/complaints", label: "Complaints", icon: <MdReportProblem />, condition: userType === "superadmin" },
    { path: "/superadmin/feedback", label: "Feedback", icon: <MdFeedback />, condition: userType === "superadmin" },
    { path: "/superadmin/admin-users", label: "Users", icon: <MdPeople />, condition: userType === "superadmin" },
  ];

  const submenuItems = {
    "/superadmin/giftcards": [
      {
        path: "/superadmin/giftcards",
        label: "Manage Giftcards"
      },
      {
        path: "/superadmin/giftcards/categories",
        label: "Giftcard Categories"
      }
    ],
  };

  return (
    <nav
      className={`fixed top-0 left-0 h-full bg-secondary-gradient shadow-xl p-5 flex flex-col z-50 transition-all duration-300 ${
        isCollapsed ? "w-20" : "w-64"
      }`}
    >
      <div className="flex items-center justify-between mb-6">
        {!isCollapsed && (
          <span className="text-lg font-bold text-white transition-all duration-300 w-full flex">
            <img src={Images.LogoWhite} alt="Logo" style={{ height: "60px" }} />
            <div className="p-2 text-sm">
              <h1>YALOO</h1>
              <p>Admin Panel</p>
            </div>
          </span>
        )}
        <button
          onClick={() => {
            setIsCollapsed(!isCollapsed);
            toggleSidebar(!isCollapsed);
          }}
          className="text-primary text-xl text-white"
        >
          <FaBars />
        </button>
      </div>

      <ul className="space-y-4">
        {menuItems.map(({ path, label, icon, condition }) => {
          if (!condition) return null;

          const hasSubmenu = submenuItems[path];
          const isOpen = location.pathname.startsWith(path);

          return (
            <li key={path}>
              {hasSubmenu ? (
                <div
                  onClick={() => toggleOpen(path)}
                  className={`flex items-center justify-between cursor-pointer py-2 pl-4 pr-4 rounded-2xl font-semibold text-white transition-all duration-300 hover-gradient-opacity ${
                    isOpen ? "bg-primary-gradient" : "hover:bg-white/20"
                  }`}
                >
                  <div className="flex items-center space-x-3">
                    <span className="text-xl text-white">{icon}</span>
                    {!isCollapsed && <span>{label}</span>}
                  </div>
                  {!isCollapsed && (
                    <MdKeyboardArrowDown
                      className={`transition-transform duration-200 ${
                        openMenus[path] ? "rotate-180" : ""
                      }`}
                    />
                  )}
                </div>
              ) : (
                <Link
                  to={path}
                  className={`flex items-center py-2 pl-4 pr-4 rounded-2xl font-semibold text-white transition-all duration-300 hover-gradient-opacity ${
                    isOpen ? "bg-primary-gradient" : "hover:bg-white/20"
                  }`}
                >
                  <span className="text-xl text-white mr-3">{icon}</span>
                  {!isCollapsed && <span>{label}</span>}
                </Link>
              )}

              {!isCollapsed && hasSubmenu && openMenus[path] && (
                <ul className="ml-10 mt-3 space-y-2 text-sm">
                  {submenuItems[path].map(({ path: subPath, label }) => (
                    <li key={subPath}>
                      <Link
                        to={subPath}
                        className={`block py-2 pl-4 rounded-2xl transition-all ${
                          location.pathname === subPath
                            ? "font-bold bg-label/20 text-white"
                            : "hover:bg-white/20 text-white/80"
                        }`}
                      >
                        {label}
                      </Link>
                    </li>
                  ))}
                </ul>
              )}
            </li>
          );
        })}
      </ul>
    </nav>
  );
}
