/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{js,ts,jsx,tsx}"],
  safelist: ["hover-gradient-opacity"],
  theme: {
    extend: {
      colors: {
        background: "#F5F5F5",
        label: "#D13584",
        input: "#A0AEC0",
        danger: "#DF0C00",
      },
      backgroundImage: {
        'primary-gradient': 'linear-gradient(to bottom right, #F5B655, #EC6046, #D13584, #854C9E)',
        'secondary-gradient': 'linear-gradient(to bottom, #140034, #470022)',
        'primary-gradient-opacity': 'linear-gradient(to right, rgba(245, 182, 85, 0.2), rgba(236, 96, 70, 0.2), rgba(209, 53, 132, 0.2), rgba(133, 76, 158, 0.2))',
      },
      fontFamily: {
        sans: ["Open Sans", "sans-serif"],
        heading: ["Open Sans", "sans-serif"],
        body: ["Open Sans", "sans-serif"],
        lexend: ["Lexend", "sans-serif"],
      },
      fontSize: {
        heading: ["25px", { lineHeight: "2.5rem", fontWeight: "700" }],
        sub_heading: ["18px", { lineHeight: "2rem", fontWeight: "700" }],
        body_bold: ["15px", { lineHeight: "1.5rem", fontWeight: "700" }],
        body: ["15px", { lineHeight: "1.5rem", fontWeight: "500" }],
        body_label: ["13px", { lineHeight: "1.5rem", fontWeight: "500" }],
        tab_heading: ["22px", { lineHeight: "2.5rem", fontWeight: "700" }],
        tab_sub_heading: ["16px", { lineHeight: "2rem", fontWeight: "700" }],
        tab_body: ["14px", { lineHeight: "1.5rem", fontWeight: "500" }],
        tab_body_bold: ["14px", { lineHeight: "1.5rem", fontWeight: "700" }],
        tab_body_label: ["12px", { lineHeight: "1.5rem", fontWeight: "500" }],
        mobile_heading: ["20px", { lineHeight: "2.5rem", fontWeight: "700" }],
        mobile_sub_heading: ["14px", { lineHeight: "2rem", fontWeight: "700" }],
        mobile_body: ["12px", { lineHeight: "1.5rem", fontWeight: "500" }],
        mobile_body_bold: ["12px", { lineHeight: "1.5rem", fontWeight: "700" }],
        mobile_body_label: [
          "11px",
          { lineHeight: "1.5rem", fontWeight: "500" },
        ],
      },
    },
  },
  plugins: [],
};
