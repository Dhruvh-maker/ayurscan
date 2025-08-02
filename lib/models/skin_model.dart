class Medicine {
  final String name;
  final String type; // 'topical', 'oral', 'otc'
  final String description;
  final List<MedicineLink> links;

  Medicine({
    required this.name,
    required this.type,
    required this.description,
    required this.links,
  });
}

class MedicineLink {
  final String storeName;
  final String url;
  final String? price;

  MedicineLink({required this.storeName, required this.url, this.price});
}

class SkinCondition {
  final String name;
  final String imageUrl;
  final String description;
  final List<Medicine> medicines;

  SkinCondition({
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.medicines,
  });
}

final List<SkinCondition> skinConditions = [
  SkinCondition(
    name: "Acne",
    imageUrl:
        "https://imgs.search.brave.com/MRebxy-g5C8r6zT1CWuvhu1lAVIQnNY5OO7HCtlnAXE/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly90aHVt/YnMuZHJlYW1zdGlt/ZS5jb20vYi90ZWVu/YWdlLWdpcmwtYWNu/ZS1wcm9ibGVtLXZp/c2l0aW5nLWRlcm1h/dG9sb2dpc3Qtc2tp/bi11bmRlci1tYWdu/aWZ5aW5nLWdsYXNz/LWNsb3NldXAtMTg4/OTM5OTAwLmpwZw",
    description:
        "Acne is a chronic skin condition that arises when the pores of the skin become clogged with oil, dead skin cells, and bacteria. It manifests as pimples, blackheads, whiteheads, or cysts, and most commonly appears on the face, back, and shoulders. It affects teenagers due to hormonal changes but can persist or appear in adulthood.\n\nCauses include hormonal imbalances, stress, poor diet, improper skin hygiene, and excessive use of oily or comedogenic products.\n\n✅ Precautions: Maintain a regular skincare routine with non-comedogenic products, avoid touching the face frequently, cleanse your face twice daily, and use sunscreen.\n\n💊 Treatment: Over-the-counter products with salicylic acid or benzoyl peroxide, prescribed topical or oral antibiotics, retinoids, hormone therapy, and in severe cases, isotretinoin. Lifestyle adjustments and dermatologist consultation are advised.",
    medicines: [
      Medicine(
        name: "Benzoyl Peroxide Gel",
        type: "topical",
        description:
            "Effective for killing acne bacteria and reducing inflammation",
        links: [
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=benzoyl+peroxide+gel+acne",
          ),
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/benzoyl-peroxide",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url:
                "https://www.apollopharmacy.in/search-medicines/benzoyl-peroxide",
          ),
        ],
      ),
      Medicine(
        name: "Salicylic Acid Face Wash",
        type: "topical",
        description: "Helps unclog pores and reduce blackheads",
        links: [
          MedicineLink(
            storeName: "Flipkart Health+",
            url:
                "https://healthplus.flipkart.com/search?q=salicylic%20acid%20face%20wash",
          ),
          MedicineLink(
            storeName: "Netmeds",
            url:
                "https://www.netmeds.com/catalogsearch/result/?q=salicylic+acid+face+wash",
          ),
          MedicineLink(
            storeName: "MedPlus",
            url: "https://www.medplusmart.com/search?name=salicylic+acid",
          ),
        ],
      ),
      Medicine(
        name: "Tretinoin Cream",
        type: "topical",
        description: "Prescription retinoid for severe acne treatment",
        links: [
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/tretinoin-cream",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/tretinoin",
          ),
        ],
      ),
    ],
  ),
  SkinCondition(
    name: "Eczema",
    imageUrl:
        "https://imgs.search.brave.com/EndpNC9ok2VngUwNiZgSkrvRQwW-uwa6ECqg4kiAXGU/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9pbWFn/ZXMuZXZlcnlkYXlo/ZWFsdGguY29tL2lt/YWdlcy9za2luLWJl/YXV0eS9lY3plbWEv/aGVhbHRoY2FyZS1w/cm92aWRlcnMtd2hv/LWhlbHAteW91LW1h/bmFnZS1lY3plbWEt/YXRvcGljLWRlcm1h/dGl0aXMtcm0tNzIy/eDQwNi5qcGc",
    description:
        "Eczema, or atopic dermatitis, is a chronic inflammatory skin disorder that leads to dry, itchy, red, and inflamed patches of skin. It typically begins in childhood but may persist into adulthood or begin later. The skin may crack, bleed, and become infected due to scratching.\n\nCommon triggers include allergens, harsh soaps, detergents, temperature extremes, and stress.\n\n✅ Precautions: Use fragrance-free moisturizers regularly, wear breathable fabrics, avoid scratching, and identify and avoid known irritants.\n\n💊 Treatment: Includes topical corticosteroids, antihistamines, emollient creams, and in some cases, immunosuppressive drugs or phototherapy under dermatological guidance.",
    medicines: [
      Medicine(
        name: "Hydrocortisone Cream",
        type: "topical",
        description:
            "Mild corticosteroid for reducing inflammation and itching",
        links: [
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=hydrocortisone+cream+eczema",
          ),
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/hydrocortisone-cream",
          ),
          MedicineLink(
            storeName: "NetMeds",
            url:
                "https://www.netmeds.com/catalogsearch/result/?q=hydrocortisone+cream",
          ),
        ],
      ),
      Medicine(
        name: "Cetirizine Tablets",
        type: "oral",
        description: "Antihistamine to reduce itching and allergic reactions",
        links: [
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/cetirizine",
          ),
          MedicineLink(
            storeName: "Flipkart Health+",
            url:
                "https://healthplus.flipkart.com/search?q=cetirizine%20tablets",
          ),
          MedicineLink(
            storeName: "Truemeds",
            url: "https://www.truemeds.in/search?name=cetirizine",
          ),
        ],
      ),
      Medicine(
        name: "Moisturizing Emollient Cream",
        type: "topical",
        description: "Daily moisturizer to prevent skin dryness",
        links: [
          MedicineLink(
            storeName: "MedPlus",
            url: "https://www.medplusmart.com/search?name=emollient+cream",
          ),
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=emollient+cream+dry+skin",
          ),
        ],
      ),
    ],
  ),
  SkinCondition(
    name: "Psoriasis",
    imageUrl:
        "https://imgs.search.brave.com/N82-kCXugoeVs-pg_q-UbkO_Oxma2xMUA6b7JyIFXTY/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9tZWRp/YS5pc3RvY2twaG90/by5jb20vaWQvNDk3/NDEzNDk1L3Bob3Rv/L3Bzb3JpYXNpcy1v/bi1lbGJvdy5qcGc_/cz02MTJ4NjEyJnc9/MCZrPTIwJmM9UHRv/OEEzSFFMczlBeVRu/a2YzTi1kZnBGNjUw/SWF6bldmdFN6ODdD/RlpGRT0",
    description:
        "Psoriasis is a long-term autoimmune skin disease that speeds up the life cycle of skin cells, causing them to build up rapidly on the surface. This leads to thick, red patches covered with silvery scales, usually on elbows, knees, scalp, and back.\n\nGenetic predisposition, stress, cold weather, skin injury, and certain medications can trigger or worsen symptoms.\n\n✅ Precautions: Keep skin moisturized, avoid harsh skin products, manage stress, and maintain a healthy lifestyle.\n\n💊 Treatment: Includes topical treatments like coal tar and corticosteroids, phototherapy, and systemic medications such as methotrexate or biologics that suppress the immune system.",
    medicines: [
      Medicine(
        name: "Coal Tar Shampoo",
        type: "topical",
        description: "Effective for scalp psoriasis treatment",
        links: [
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/coal-tar-shampoo",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/coal-tar",
          ),
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=coal+tar+shampoo+psoriasis",
          ),
        ],
      ),
      Medicine(
        name: "Clobetasol Propionate Cream",
        type: "topical",
        description: "Strong corticosteroid for severe psoriasis patches",
        links: [
          MedicineLink(
            storeName: "NetMeds",
            url:
                "https://www.netmeds.com/catalogsearch/result/?q=clobetasol+propionate",
          ),
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/clobetasol-propionate",
          ),
        ],
      ),
      Medicine(
        name: "Calcipotriol Ointment",
        type: "topical",
        description: "Vitamin D analog for psoriasis treatment",
        links: [
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/calcipotriol",
          ),
          MedicineLink(
            storeName: "Truemeds",
            url: "https://www.truemeds.in/search?name=calcipotriol",
          ),
        ],
      ),
    ],
  ),
  SkinCondition(
    name: "Rosacea",
    imageUrl:
        "https://imgs.search.brave.com/Yj9CPyd6TBR1I0LTqQhsCGbipNqMGHmRgF69VnZv1cs/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9jZG4u/aGVsbG9zZWhhdC5j/b20vd3AtY29udGVu/dC91cGxvYWRzLzIw/MjMvMTEvYzVlYzli/N2Itcm9zYWNlYS5q/cGc_dz0zODQwJnE9/MTAw",
    description:
        "Rosacea is a chronic skin condition primarily affecting the face, causing redness, visible blood vessels, swelling, and sometimes acne-like breakouts. It may also cause eye irritation.\n\nTriggers include sun exposure, spicy foods, alcohol, hot beverages, and emotional stress.\n\n✅ Precautions: Use sunscreen daily, avoid known triggers, use gentle skincare, and avoid exfoliating products.\n\n💊 Treatment: Topical antibiotics such as metronidazole, oral tetracyclines, laser therapy for visible blood vessels, and isotretinoin for severe cases under medical supervision.",
    medicines: [
      Medicine(
        name: "Metronidazole Gel",
        type: "topical",
        description: "Topical antibiotic for reducing rosacea inflammation",
        links: [
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/metronidazole-gel",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/metronidazole",
          ),
          MedicineLink(
            storeName: "NetMeds",
            url:
                "https://www.netmeds.com/catalogsearch/result/?q=metronidazole+gel",
          ),
        ],
      ),
      Medicine(
        name: "Doxycycline Capsules",
        type: "oral",
        description: "Oral antibiotic for moderate to severe rosacea",
        links: [
          MedicineLink(
            storeName: "Flipkart Health+",
            url:
                "https://healthplus.flipkart.com/search?q=doxycycline%20capsules",
          ),
          MedicineLink(
            storeName: "MedPlus",
            url: "https://www.medplusmart.com/search?name=doxycycline",
          ),
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=doxycycline+capsules",
          ),
        ],
      ),
      Medicine(
        name: "Gentle Sunscreen SPF 30+",
        type: "topical",
        description: "Daily sun protection to prevent rosacea flare-ups",
        links: [
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=sunscreen+sensitive+skin+spf+30",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/sunscreen",
          ),
        ],
      ),
    ],
  ),
  SkinCondition(
    name: "Vitiligo",
    imageUrl:
        "https://imgs.search.brave.com/opWPxuUDSn-cIseUwZeb_wOqz6UnH5U-nQRwVzcQITE/rs:fit:0:180:1:0/g:ce/aHR0cHM6Ly9wYWxt/YmVhY2hkZXJtYXRv/bG9neWdyb3VwLmNv/bS93cC1jb250ZW50/L3VwbG9hZHMvMjAy/NS8wNS9zaHV0dGVy/c3RvY2tfMTIzMTY1/MDQwOS0yNTB4MTY3/LmpwZw",
    description:
        "Vitiligo is a condition in which pigment-producing cells (melanocytes) are destroyed, resulting in white patches on the skin. The exact cause is unknown but is believed to be autoimmune. It may affect any part of the body including hair and eyes.\n\nIt is non-contagious and may be associated with thyroid disorders or other autoimmune diseases.\n\n✅ Precautions: Use sunscreen to prevent sunburn on depigmented areas, avoid tanning, and wear protective clothing.\n\n💊 Treatment: Includes topical corticosteroids, calcineurin inhibitors, light therapy (narrowband UVB), depigmentation of unaffected skin, and in some cases, skin grafting or micropigmentation.",
    medicines: [
      Medicine(
        name: "Tacrolimus Ointment",
        type: "topical",
        description: "Calcineurin inhibitor for vitiligo treatment",
        links: [
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/tacrolimus-ointment",
          ),
          MedicineLink(
            storeName: "NetMeds",
            url: "https://www.netmeds.com/catalogsearch/result/?q=tacrolimus",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/tacrolimus",
          ),
        ],
      ),
      Medicine(
        name: "Psoralen Tablets",
        type: "oral",
        description: "Used with light therapy (PUVA treatment)",
        links: [
          MedicineLink(
            storeName: "Truemeds",
            url: "https://www.truemeds.in/search?name=psoralen",
          ),
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/psoralen",
          ),
        ],
      ),
      Medicine(
        name: "High SPF Sunscreen",
        type: "topical",
        description: "Essential protection for depigmented areas",
        links: [
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=high+spf+sunscreen+50",
          ),
          MedicineLink(
            storeName: "MedPlus",
            url: "https://www.medplusmart.com/search?name=sunscreen+spf+50",
          ),
        ],
      ),
    ],
  ),
  SkinCondition(
    name: "Melasma",
    imageUrl:
        "https://imgs.search.brave.com/kgFdaKfjVCfjQxpZxPEpsndcYaNOwpDWzRIuw_s0KNY/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly9pbWFn/ZXMuY3RmYXNzZXRz/Lm5ldC82bTliZDEz/dDc3NnEvNXhPY1Zm/Vk9iRElwcHlHRUt5/NmdtLzdmM2IwYTM0/MTdmMzVjNjk2ZDJh/NWNjYWQzODY5YWYw/L21lbGFzbWFfcHJl/Z25hbmN5X21hc2st/aGVyby1zaHV0dGVy/c3RvY2tfMTQzMzcw/MjI4OC53ZWJwP2Zt/PXdlYnAmcT05MA",
    description:
        "Melasma is a common skin condition that results in brown or grayish-brown patches, mainly on the face, particularly the cheeks, forehead, and upper lip. It is more common in women and can be triggered by hormonal changes such as pregnancy or birth control, and sun exposure.\n\n✅ Precautions: Avoid direct sun exposure, wear wide-brimmed hats, and use a high-SPF broad-spectrum sunscreen daily.\n\n💊 Treatment: Topical skin-lightening agents like hydroquinone, tretinoin, azelaic acid, and chemical peels. Advanced options include laser therapy and microneedling but should be done under dermatological care",
    medicines: [
      Medicine(
        name: "Hydroquinone Cream 2%",
        type: "topical",
        description: "Skin lightening agent for melasma treatment",
        links: [
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/hydroquinone-cream",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/hydroquinone",
          ),
          MedicineLink(
            storeName: "NetMeds",
            url:
                "https://www.netmeds.com/catalogsearch/result/?q=hydroquinone+cream",
          ),
        ],
      ),
      Medicine(
        name: "Tretinoin Cream 0.025%",
        type: "topical",
        description: "Retinoid for skin renewal and melasma treatment",
        links: [
          MedicineLink(
            storeName: "Truemeds",
            url: "https://www.truemeds.in/search?name=tretinoin+cream",
          ),
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/tretinoin-0.025",
          ),
        ],
      ),
      Medicine(
        name: "Azelaic Acid Cream",
        type: "topical",
        description: "Gentle skin lightening and anti-inflammatory agent",
        links: [
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=azelaic+acid+cream+melasma",
          ),
          MedicineLink(
            storeName: "MedPlus",
            url: "https://www.medplusmart.com/search?name=azelaic+acid",
          ),
        ],
      ),
    ],
  ),
  SkinCondition(
    name: "Hives",
    imageUrl:
        "https://imgs.search.brave.com/B9UO7UskdW7D3gigztWawabh3vztyjp6wc2ZjRLDw1Q/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9kZXJt/c2tpbmhlYWx0aC5j/b20vd3AtY29udGVu/dC91cGxvYWRzLzIw/MjIvMDUvaGl2ZXMt/aGVyby5qcGVn",
    description:
        "Hives, or urticaria, are red, raised, and itchy welts on the skin that appear suddenly and can vary in size and shape. They are usually caused by allergic reactions to foods, medications, insect bites, or environmental factors.\n\nThey may last a few hours to several days and can be acute or chronic.\n\n✅ Precautions: Avoid known allergens, wear loose-fitting clothes, and stay in cool environments.\n\n💊 Treatment: Antihistamines to relieve itching and swelling, corticosteroids in severe cases, and epinephrine for life-threatening allergic reactions like anaphylaxis.",
    medicines: [
      Medicine(
        name: "Loratadine Tablets",
        type: "oral",
        description: "Non-drowsy antihistamine for hives relief",
        links: [
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=loratadine+tablets+10mg",
          ),
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/loratadine",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/loratadine",
          ),
        ],
      ),
      Medicine(
        name: "Diphenhydramine Cream",
        type: "topical",
        description: "Topical antihistamine for localized itching",
        links: [
          MedicineLink(
            storeName: "NetMeds",
            url:
                "https://www.netmeds.com/catalogsearch/result/?q=diphenhydramine+cream",
          ),
          MedicineLink(
            storeName: "Flipkart Health+",
            url:
                "https://healthplus.flipkart.com/search?q=antihistamine%20cream",
          ),
        ],
      ),
      Medicine(
        name: "Prednisolone Tablets",
        type: "oral",
        description: "Corticosteroid for severe hives (prescription required)",
        links: [
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/prednisolone-tablets",
          ),
          MedicineLink(
            storeName: "Truemeds",
            url: "https://www.truemeds.in/search?name=prednisolone",
          ),
        ],
      ),
    ],
  ),
  SkinCondition(
    name: "Warts",
    imageUrl:
        "https://imgs.search.brave.com/uohT-BGL4gZkYu44840Dwbpo86Jqd1JSd1yu9lcTlco/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly93d3cu/bWF5b2NsaW5pYy5v/cmcvLS9tZWRpYS9r/Y21zL2dicy9wYXRp/ZW50LWNvbnN1bWVy/L2ltYWdlcy8yMDEz/LzExLzE1LzE3LzM5/L2RzMDA5MDZfLWRz/MDAzNzBfaW0wMzkw/Ml9tY2RjN19jb21t/b25fd2FydHN0aHVf/anBnLmpwZw",
    description:
        "Warts are small, rough, and grainy skin growths caused by the human papillomavirus (HPV). They often appear on hands, feet, or genitals and are contagious through direct or indirect contact.\n\nThey may disappear on their own but can persist for years.\n\n✅ Precautions: Do not pick at warts, avoid sharing personal items, keep affected areas dry, and use flip-flops in public showers.\n\n💊 Treatment: Over-the-counter salicylic acid products, cryotherapy (freezing), laser therapy, or minor surgery. Some warts may require multiple treatments for removal.",
    medicines: [
      Medicine(
        name: "Salicylic Acid Solution",
        type: "topical",
        description: "Over-the-counter wart removal treatment",
        links: [
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=salicylic+acid+wart+removal",
          ),
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/salicylic-acid-solution",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url:
                "https://www.apollopharmacy.in/search-medicines/salicylic-acid",
          ),
        ],
      ),
      Medicine(
        name: "Imiquimod Cream",
        type: "topical",
        description: "Immune response modifier for stubborn warts",
        links: [
          MedicineLink(
            storeName: "NetMeds",
            url:
                "https://www.netmeds.com/catalogsearch/result/?q=imiquimod+cream",
          ),
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/imiquimod",
          ),
        ],
      ),
      Medicine(
        name: "Cryotherapy Kit",
        type: "otc",
        description: "At-home freezing treatment for warts",
        links: [
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=wart+removal+cryotherapy+kit",
          ),
          MedicineLink(
            storeName: "MedPlus",
            url: "https://www.medplusmart.com/search?name=wart+removal",
          ),
        ],
      ),
    ],
  ),
  SkinCondition(
    name: "Fungal Infections",
    imageUrl:
        "https://imgs.search.brave.com/51BYaHPb70VsNDHZeVdmai-goywj0L2T4khEVZLGSC0/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly93d3cu/c3VuY29hc3Rza2lu/LmNvbS93cC1jb250/ZW50L3NtdXNoLXdl/YnAvMjAyMy8xMC9m/dW5nYWwtc2tpbi1p/bmZlY3Rpb25zLnBu/Zy53ZWJw",
    description:
        "Fungal infections are caused by fungi thriving in warm, moist environments and include athlete's foot, ringworm, jock itch, and candidiasis. They cause itching, redness, flaking, and in some cases, blisters or discharge.\n\nThese infections are highly contagious and can spread through skin contact or shared surfaces.\n\n✅ Precautions: Keep skin clean and dry, wear breathable clothing, avoid sharing towels or shoes, and use antifungal powders in sweaty areas.\n\n💊 Treatment: Topical antifungal creams like clotrimazole, terbinafine, or miconazole, and oral antifungal medications for extensive infections",
    medicines: [
      Medicine(
        name: "Clotrimazole Cream",
        type: "topical",
        description: "Broad-spectrum antifungal for most fungal infections",
        links: [
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=clotrimazole+cream+antifungal",
          ),
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/clotrimazole-cream",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/clotrimazole",
          ),
        ],
      ),
      Medicine(
        name: "Terbinafine Cream",
        type: "topical",
        description: "Effective for athlete's foot and ringworm",
        links: [
          MedicineLink(
            storeName: "NetMeds",
            url:
                "https://www.netmeds.com/catalogsearch/result/?q=terbinafine+cream",
          ),
          MedicineLink(
            storeName: "Flipkart Health+",
            url: "https://healthplus.flipkart.com/search?q=terbinafine%20cream",
          ),
          MedicineLink(
            storeName: "MedPlus",
            url: "https://www.medplusmart.com/search?name=terbinafine",
          ),
        ],
      ),
      Medicine(
        name: "Fluconazole Tablets",
        type: "oral",
        description: "Oral antifungal for severe or widespread infections",
        links: [
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/fluconazole-tablets",
          ),
          MedicineLink(
            storeName: "Truemeds",
            url: "https://www.truemeds.in/search?name=fluconazole",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/fluconazole",
          ),
        ],
      ),
    ],
  ),
  SkinCondition(
    name: "Impetigo",
    imageUrl:
        "https://imgs.search.brave.com/5HcAF46TlDjTI8nNn1E94jf4DvP1jH55xaeSxEkhSGo/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly93d3cu/Y2RjLmdvdi9ncm91/cC1hLXN0cmVwL21l/ZGlhL2ltYWdlcy8y/MDI0LzA5L0lNUEVU/SUdPLTNfcmVzaXpl/ZC5qcGc",
    description:
        "Impetigo is a highly contagious bacterial skin infection, most common in children, that causes red sores, usually around the nose and mouth. These sores burst and develop honey-colored crusts.\n\nIt is caused by Staphylococcus or Streptococcus bacteria and spreads through close contact or shared items.\n\n✅ Precautions: Maintain hygiene, wash hands frequently, avoid touching sores, and disinfect surfaces and personal items.\n\n💊 Treatment: Topical antibiotic creams such as mupirocin, oral antibiotics in more widespread cases, and keeping lesions clean and covered until healed.",
    medicines: [
      Medicine(
        name: "Mupirocin Ointment",
        type: "topical",
        description:
            "Topical antibiotic specifically effective against impetigo",
        links: [
          MedicineLink(
            storeName: "PharmEasy",
            url: "https://pharmeasy.in/search/mupirocin-ointment",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/mupirocin",
          ),
          MedicineLink(
            storeName: "NetMeds",
            url:
                "https://www.netmeds.com/catalogsearch/result/?q=mupirocin+ointment",
          ),
        ],
      ),
      Medicine(
        name: "Amoxicillin Capsules",
        type: "oral",
        description:
            "Oral antibiotic for widespread impetigo (prescription required)",
        links: [
          MedicineLink(
            storeName: "Flipkart Health+",
            url:
                "https://healthplus.flipkart.com/search?q=amoxicillin%20capsules",
          ),
          MedicineLink(
            storeName: "Truemeds",
            url: "https://www.truemeds.in/search?name=amoxicillin",
          ),
          MedicineLink(
            storeName: "MedPlus",
            url: "https://www.medplusmart.com/search?name=amoxicillin",
          ),
        ],
      ),
      Medicine(
        name: "Antiseptic Solution",
        type: "topical",
        description: "For cleaning and disinfecting affected areas",
        links: [
          MedicineLink(
            storeName: "Amazon India",
            url: "https://www.amazon.in/s?k=antiseptic+solution+wound+care",
          ),
          MedicineLink(
            storeName: "Apollo Pharmacy",
            url: "https://www.apollopharmacy.in/search-medicines/antiseptic",
          ),
        ],
      ),
    ],
  ),
];
