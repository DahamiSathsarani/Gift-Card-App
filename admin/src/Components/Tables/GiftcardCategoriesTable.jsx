import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { FaPlus, FaEdit, FaTrash } from "react-icons/fa";
import { Images } from "../../assets/Images/images";
import { create_category, delete_category, activate_category } from "../../Api/GiftcardAPI";

export default function GiftcardCategoriesTable({ data }) {
    const navigate = useNavigate();
    const [showPopup, setShowPopup] = useState(false);
    const [categoryName, setCategoryName] = useState("");
    const [icon, setIcon] = useState(null);
    const [designs, setDesigns] = useState([]);
    const [iconPreview, setIconPreview] = useState(null);
    const [designPreviews, setDesignPreviews] = useState([]);

    const handleCreate = async () => {
        const formData = new FormData();
        formData.append("category_name", categoryName);
        if (icon) formData.append("icon", icon);
        designs.forEach((file) => {
            formData.append("designs", file);
        });

        try {
            await create_category(formData);
            setShowPopup(false);
            setCategoryName("");
            setIcon(null);
            setDesigns([]);
            navigate(0);
        } catch (error) {
            console.error("Failed to create category:", error);
        }
    };

    const handleDeleteCategory = async (id) => {
        if (window.confirm('Are you sure you want to delete this category?')) {
            try {
            const response = await delete_category(id);
            console.log('Deleted:', response);
            navigate(0);
            } catch (error) {
            console.error('Error deleting category:', error);
            }
        }
    };

    const handleActivateCategory = async (id) => {
        try {
            await activate_category(id);
            navigate(0); 
        } catch (error) {
            console.error('Failed to activate category:', error);
        }
    };

    const activeCategories = data.filter(cat => cat.status === 'ACTIVE');
    const inactiveCategories = data.filter(cat => cat.status === 'INACTIVE');

    const renderCategoryCards = (categories) => (
        <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 xl:grid-cols-4 gap-6">
            {categories.map((category) => {
                const designs = category.category_designs ?? [];

                return (
                    <div key={category.id} className="bg-white shadow-md rounded-xl p-4 space-y-4 hover:shadow-lg hover:scale-105 transition-all duration-300 ease-in-out cursor-pointer">
                        <div className="flex items-center gap-3">
                            <img
                                src={category.icon || Images.Logo}
                                alt={`${category.category_name} icon`}
                                className="w-8 h-8 object-contain"
                            />
                            <h3 className="text-lg font-semibold text-gray-700">{category.category_name}</h3>
                        </div>

                        <div className="grid grid-cols-2 gap-2">
                            {(category.category_designs ?? []).slice(0, 2).map((img, i) => (
                                <img
                                    key={i}
                                    src={img.design}
                                    alt={`Design ${i}`}
                                    className="w-full h-20 object-cover rounded-md"
                                />
                            ))}
                            {designs.length > 2 && (
                                <div className="text-sm text-gray-500 col-span-2">
                                    +{designs.length - 2} more designs
                                </div>
                            )}
                        </div>

                        <div className="flex justify-end gap-2">
                            <button className="text-blue-500 hover:text-blue-700">
                                <FaEdit />
                            </button>
                            {category.status === 'ACTIVE' ? (
                                <button className="text-red-500 hover:text-red-700" onClick={() => handleDeleteCategory(category.id)}>
                                    <FaTrash />
                                </button>
                            ) : (
                                <button className="text-green-500 hover:text-green-700" onClick={() => handleActivateCategory(category.id)}>
                                    <FaPlus />
                                </button>
                            )}
                        </div>
                    </div>
                );
            })}
        </div>
    );

     return (
        <div className="p-2">
            <div className="flex justify-end items-center mb-2">
                <button
                    className="flex items-center gap-2 bg-primary-gradient text-white px-4 py-2 rounded-xl shadow hover:opacity-90 transition"
                    onClick={() => setShowPopup(true)}
                >
                    <FaPlus />
                    <span>Add New Category</span>
                </button>
            </div>

            <h2 className="text-xl font-bold text-gray-800 mb-4">Active Categories</h2>
            {renderCategoryCards(activeCategories)}

            {inactiveCategories.length > 0 && (
                <>
                    <h2 className="text-xl font-bold text-gray-800 mt-10 mb-4">Inactive Categories</h2>
                    {renderCategoryCards(inactiveCategories)}
                </>
            )}

            {showPopup && (
                <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 backdrop-blur-sm">
                    <div className="bg-white w-full max-w-lg rounded-2xl p-6 sm:p-8 shadow-2xl transform transition-all duration-300 animate-fade-in">
                        <div className="flex justify-between items-center mb-6">
                            <h2 className="text-2xl font-semibold text-gray-800">Add New Category</h2>
                            <button
                                onClick={() => setShowPopup(false)}
                                className="text-gray-500 hover:text-red-500 transition"
                            >
                                ✕
                            </button>
                        </div>

                        <div className="space-y-4">
                            <div>
                                <label className="block text-sm font-medium text-gray-700 mb-1">Category Name</label>
                                <input
                                    type="text"
                                    value={categoryName}
                                    onChange={(e) => setCategoryName(e.target.value)}
                                    placeholder="e.g., Birthday Gifts"
                                    className="w-full px-4 py-2 border rounded-lg shadow-sm focus:ring-2 focus:ring-primary focus:outline-none"
                                />
                            </div>

                            <div>
                                <label className="block text-sm font-medium text-gray-700 mb-1">Category Icon</label>
                                <input
                                    type="file"
                                    accept="image/*"
                                    onChange={(e) => setIcon(e.target.files[0])}
                                    className="w-full border rounded-lg p-2 text-sm file:mr-4 file:py-1 file:px-3 file:border-0 file:text-white file:bg-secondary-gradient file:rounded-md"
                                />
                            </div>

                            <div>
                                <label className="block text-sm font-medium text-gray-700 mb-1">Design Images</label>
                                <input
                                    type="file"
                                    multiple
                                    accept="image/*"
                                    onChange={(e) => {
                                        const files = Array.from(e.target.files);
                                        setDesigns(prev => [...prev, ...files]);
                                        setDesignPreviews(prev => [...prev, ...files.map(file => URL.createObjectURL(file))]);
                                    }}
                                    className="w-full border rounded-lg p-2 text-sm file:mr-4 file:py-1 file:px-3 file:border-0 file:text-white file:bg-secondary-gradient file:rounded-md"
                                    />
                                <div className="flex gap-2 overflow-x-auto mb-4">
                                    {designPreviews.map((src, idx) => (
                                        <img
                                        key={idx}
                                        src={src}
                                        alt={`Design preview ${idx + 1}`}
                                        className="w-20 h-20 object-cover rounded-md"
                                        />
                                    ))}
                                </div>
                            </div>
                        </div>

                        <div className="flex justify-end mt-6 gap-3">
                            <button
                                onClick={() => setShowPopup(false)}
                                className="px-4 py-2 text-gray-600 bg-gray-100 rounded-lg hover:bg-gray-200 transition"
                            >
                                Cancel
                            </button>
                            <button
                                onClick={handleCreate}
                                className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition font-semibold"
                            >
                                Create
                            </button>
                        </div>
                    </div>
                </div>
            )}
        </div>
    );

};
