import '../models/meal.dart';

class ExtraRecipes {
  // Alternatif nama wilayah dan negara.
  static const Map<String, String> countries = {
    'Afghan': 'Afghanistan',
    'Albanian': 'Albania',
    'Algerian': 'Algeria',
    'American': 'United States',
    'Andorran': 'Andorra',
    'Angolan': 'Angola',
    'Antiguan, Barbudan': 'Antigua and Barbuda',
    'Argentine': 'Argentina',
    'Armenian': 'Armenia',
    'Aruban': 'Aruba',
    'Australian': 'Australia',
    'Austrian': 'Austria',
    'Azerbaijani': 'Azerbaijan',
    'Bahamian': 'Bahamas',
    'Bahraini': 'Bahrain',
    'Bangladeshi': 'Bangladesh',
    'Barbadian': 'Barbados',
    'Belarusian': 'Belarus',
    'Belgian': 'Belgium',
    'Belizean': 'Belize',
    'Bhutanese': 'Bhutan',
    'Bolivian': 'Bolivia',
    'Bosnian': 'Bosnia and Herzegovina',
    'Brazilian': 'Brazil',
    'British': 'United Kingdom',
    'Bruneian': 'Brunei',
    'Bulgarian': 'Bulgaria',
    'Cambodian': 'Cambodia',
    'Cameroonian': 'Cameroon',
    'Canadian': 'Canada',
    'Chilean': 'Chile',
    'Chinese': 'China',
    'Colombian': 'Colombia',
    'Costa Rican': 'Costa Rica',
    'Croatian': 'Croatia',
    'Cuban': 'Cuba',
    'Czech': 'Czech Republic',
    'Danish': 'Denmark',
    'Dutch': 'Netherlands',
    'Ecuadorian': 'Ecuador',
    'Egyptian': 'Egypt',
    'Ethiopian': 'Ethiopia',
    'Filipino': 'Philippines',
    'Finnish': 'Finland',
    'French': 'France',
    'Georgian': 'Georgia',
    'German': 'Germany',
    'Ghanaian': 'Ghana',
    'Greek': 'Greece',
    'Guatemalan': 'Guatemala',
    'Hungarian': 'Hungary',
    'Icelandic': 'Iceland',
    'Indian': 'India',
    'Indonesian': 'Indonesia',
    'Iranian': 'Iran',
    'Iraqi': 'Iraq',
    'Irish': 'Ireland',
    'Italian': 'Italy',
    'Jamaican': 'Jamaica',
    'Japanese': 'Japan',
    'Jordanian': 'Jordan',
    'Kazakh': 'Kazakhstan',
    'Kenyan': 'Kenya',
    'Korean': 'South Korea',
    'Kuwaiti': 'Kuwait',
    'Laotian': 'Laos',
    'Lebanese': 'Lebanon',
    'Malaysian': 'Malaysia',
    'Maldivian': 'Maldives',
    'Mexican': 'Mexico',
    'Mongolian': 'Mongolia',
    'Moroccan': 'Morocco',
    'Nepalese': 'Nepal',
    'Nigerian': 'Nigeria',
    'Norwegian': 'Norway',
    'Omani': 'Oman',
    'Pakistani': 'Pakistan',
    'Peruvian': 'Peru',
    'Polish': 'Poland',
    'Portuguese': 'Portugal',
    'Qatari': 'Qatar',
    'Romanian': 'Romania',
    'Russian': 'Russia',
    'Saudi Arabian': 'Saudi Arabia',
    'Serbian': 'Serbia',
    'Singaporean': 'Singapore',
    'South African': 'South Africa',
    'Spanish': 'Spain',
    'Sri Lankan': 'Sri Lanka',
    'Swedish': 'Sweden',
    'Swiss': 'Switzerland',
    'Syrian': 'Syria',
    'Taiwanese': 'Taiwan',
    'Thai': 'Thailand',
    'Tunisian': 'Tunisia',
    'Turkish': 'Turkey',
    'Ukrainian': 'Ukraine',
    'Uruguayan': 'Uruguay',
    'Uzbek': 'Uzbekistan',
    'Venezuelan': 'Venezuela',
    'Vietnamese': 'Vietnam',
    'Yemeni': 'Yemen',
    'Zimbabwean': 'Zimbabwe',
  };

  static String normalize(String value) {
    return value.trim().toLowerCase();
  }

  static List<String> aliases(String area) {
    final result = <String>{area.trim()};

    for (final entry in countries.entries) {
      if (normalize(entry.key) == normalize(area) ||
          normalize(entry.value) == normalize(area)) {
        result.add(entry.key);
        result.add(entry.value);
      }
    }

    return result.toList();
  }

  // Kata kunci alternatif untuk pencarian API.
  static const Map<String, List<String>> keywords = {
    'Afghan': ['Kabuli Pulao', 'Bolani', 'Mantu'],
    'Albanian': ['Tave Kosi', 'Fergese'],
    'Andorran': ['Trinxat', 'Escudella'],
    'Angolan': ['Muamba de Galinha', 'Moamba'],
    'Costa Rican': ['Gallo Pinto', 'Casado'],
    'Argentine': ['Empanadas', 'Chimichurri'],
    'Armenian': ['Khorovats', 'Harissa'],
    'Austrian': ['Wiener Schnitzel', 'Kaiserschmarrn'],
    'Bangladeshi': ['Khichuri', 'Bhuna Khichuri'],
    'Bhutanese': ['Ema Datshi'],
    'Bolivian': ['Pique Macho', 'Saltenas'],
    'Brazilian': ['Feijoada', 'Brigadeiro'],
    'Cambodian': ['Fish Amok'],
    'Chilean': ['Pastel de Choclo'],
    'Colombian': ['Arepas', 'Ajiaco'],
    'Cuban': ['Ropa Vieja'],
    'Ethiopian': ['Misir Wat', 'Doro Wat'],
    'Finnish': ['Lohikeitto'],
    'Georgian': ['Khachapuri'],
    'Ghanaian': ['Jollof Rice', 'Red Red'],
    'Hungarian': ['Goulash'],
    'Icelandic': ['Plokkfiskur'],
    'Laotian': ['Larb'],
    'Nepalese': ['Dal Bhat', 'Momo'],
    'Peruvian': ['Lomo Saltado'],
    'Swiss': ['Rosti'],
    'Venezuelan': ['Arepas'],
    'Yemeni': ['Saltah'],
  };

  static List<String> searchKeywords(String area) {
    final result = <String>{};

    for (final alias in aliases(area)) {
      for (final entry in keywords.entries) {
        if (normalize(entry.key) == normalize(alias)) {
          result.addAll(entry.value);
        }
      }
    }

    return result.toList();
  }

  // Koleksi resep tambahan.
  // Digunakan jika resep dari API tidak tersedia.
  static const List<Meal> recipes = [
    // AFGHANISTAN
    Meal(
      id: 'local_afghan_001',
      name: 'Kabuli Pulao',
      image: '',
      category: 'Rice',
      area: 'Afghan',
      ingredients: [
        '300 g beras basmati',
        '300 g daging sapi',
        '2 buah wortel',
        '50 g kismis',
        '1 buah bawang bombai',
        '2 siung bawang putih',
        '1 sdt jintan',
        '2 sdm minyak',
        '600 ml kaldu',
        'Garam secukupnya',
      ],
      instructions: 'Cuci beras hingga bersih. '
          'Tumis bawang bombai dan bawang putih. '
          'Masukkan daging, jintan, garam dan kaldu. '
          'Masak hingga daging empuk. '
          'Tumis wortel dan kismis secara terpisah. '
          'Masak beras menggunakan kaldu secukupnya '
          'hingga matang. Sajikan bersama daging, '
          'wortel dan kismis.',
    ),

    Meal(
      id: 'local_afghan_002',
      name: 'Bolani Kentang',
      image: '',
      category: 'Vegetarian',
      area: 'Afghan',
      ingredients: [
        '250 g tepung terigu',
        '150 ml air',
        '2 buah kentang',
        '2 batang daun bawang',
        '1 sdt garam',
        '3 sdm minyak',
      ],
      instructions: 'Campur tepung, air dan garam. '
          'Uleni hingga membentuk adonan. '
          'Rebus kentang hingga empuk lalu haluskan. '
          'Campurkan kentang dengan daun bawang. '
          'Pipihkan adonan dan masukkan isian kentang. '
          'Lipat kemudian goreng hingga keemasan.',
    ),

    // ALBANIA
    Meal(
      id: 'local_albanian_001',
      name: 'Tave Kosi',
      image: '',
      category: 'Lamb',
      area: 'Albanian',
      ingredients: [
        '400 g daging domba',
        '400 g yoghurt tawar',
        '2 butir telur',
        '50 g beras',
        '2 sdm tepung terigu',
        '2 sdm mentega',
        'Garam dan lada secukupnya',
      ],
      instructions: 'Bumbui daging dengan garam dan lada. '
          'Masak hingga daging empuk. '
          'Masak beras hingga setengah matang. '
          'Lelehkan mentega lalu masukkan tepung. '
          'Campurkan yoghurt dan telur. '
          'Susun daging serta beras dalam loyang. '
          'Tuangkan campuran yoghurt. '
          'Panggang pada suhu 180 derajat Celsius '
          'hingga isian matang dan bagian atas mengeras.',
    ),

    // ANDORRA
    Meal(
      id: 'local_andorran_001',
      name: 'Trinxat',
      image: '',
      category: 'Vegetarian',
      area: 'Andorran',
      ingredients: [
        '400 g kentang',
        '250 g kubis',
        '3 siung bawang putih',
        '2 sdm minyak zaitun',
        'Garam secukupnya',
        'Lada secukupnya',
      ],
      instructions: 'Rebus kentang dan kubis hingga empuk. '
          'Tiriskan dan haluskan secara kasar. '
          'Tumis bawang putih dengan minyak zaitun. '
          'Masukkan kentang dan kubis. '
          'Tambahkan garam serta lada. '
          'Pipihkan campuran dalam wajan dan masak '
          'hingga kedua sisi keemasan.',
    ),

    // ANGOLA
    Meal(
      id: 'local_angolan_001',
      name: 'Muamba de Galinha',
      image: '',
      category: 'Chicken',
      area: 'Angolan',
      ingredients: [
        '500 g ayam',
        '2 buah tomat',
        '1 buah bawang bombai',
        '3 siung bawang putih',
        '150 g okra',
        '150 g labu',
        '2 sdm minyak sawit merah',
        '300 ml air',
        'Garam dan lada secukupnya',
      ],
      instructions: 'Tumis bawang bombai dan bawang putih. '
          'Masukkan ayam hingga kecokelatan. '
          'Tambahkan tomat, minyak sawit dan air. '
          'Masukkan labu dan masak hingga empuk. '
          'Tambahkan okra menjelang akhir memasak. '
          'Pastikan ayam matang dengan suhu internal '
          'minimal 74 derajat Celsius.',
    ),

    // COSTA RICA
    Meal(
      id: 'local_costarica_001',
      name: 'Gallo Pinto',
      image: '',
      category: 'Breakfast',
      area: 'Costa Rican',
      ingredients: [
        '300 g nasi matang',
        '200 g kacang hitam matang',
        '1 buah bawang bombai',
        '1 buah paprika merah',
        '2 siung bawang putih',
        '2 sdm minyak goreng',
        '2 sdm Salsa Lizano',
        'Daun ketumbar secukupnya',
        'Garam secukupnya',
      ],
      instructions: 'Cincang bawang bombai, bawang putih '
          'dan paprika. Panaskan minyak. '
          'Tumis bawang dan paprika hingga harum. '
          'Masukkan kacang hitam serta sedikit '
          'air rebusan kacang. Tambahkan Salsa Lizano. '
          'Masukkan nasi dan aduk hingga panas merata. '
          'Tambahkan daun ketumbar dan garam. '
          'Sajikan selagi hangat.',
    ),

    Meal(
      id: 'local_costarica_002',
      name: 'Casado',
      image: '',
      category: 'Chicken',
      area: 'Costa Rican',
      ingredients: [
        '200 g nasi matang',
        '150 g kacang hitam matang',
        '200 g dada ayam',
        '1 buah pisang plantain matang',
        '1 buah tomat',
        '100 g selada',
        '2 sdm minyak',
        'Garam dan lada secukupnya',
      ],
      instructions: 'Bumbui dada ayam dengan garam dan lada. '
          'Masak ayam hingga suhu internal mencapai '
          '74 derajat Celsius. '
          'Iris pisang dan goreng hingga keemasan. '
          'Hangatkan kacang hitam. '
          'Siapkan selada dan irisan tomat. '
          'Sajikan nasi, kacang, ayam, pisang '
          'dan salad dalam satu piring.',
    ),

    // ARGENTINA
    Meal(
      id: 'local_argentina_001',
      name: 'Empanadas Argentinas',
      image: '',
      category: 'Beef',
      area: 'Argentine',
      ingredients: [
        '250 g tepung terigu',
        '100 ml air',
        '50 g mentega',
        '250 g daging sapi cincang',
        '1 buah bawang bombai',
        '1 butir telur rebus',
        '1 sdt paprika bubuk',
        'Garam secukupnya',
      ],
      instructions: 'Buat adonan dari tepung, mentega dan air. '
          'Tumis bawang bombai dan daging cincang '
          'hingga matang. Tambahkan paprika dan garam. '
          'Campurkan potongan telur rebus. '
          'Pipihkan adonan berbentuk lingkaran. '
          'Masukkan isian kemudian lipat dan rapatkan. '
          'Panggang pada suhu 190 derajat Celsius '
          'hingga kulit berwarna keemasan.',
    ),

    // ARMENIA
    Meal(
      id: 'local_armenia_001',
      name: 'Khorovats',
      image: '',
      category: 'Beef',
      area: 'Armenian',
      ingredients: [
        '500 g daging sapi',
        '2 buah bawang bombai',
        '2 buah tomat',
        '1 buah paprika',
        '2 sdm minyak zaitun',
        '1 sdt lada hitam',
        'Garam secukupnya',
      ],
      instructions: 'Potong daging menjadi beberapa bagian. '
          'Campurkan dengan bawang, minyak, '
          'garam dan lada. Simpan dalam kulkas '
          'selama satu jam. '
          'Tusuk daging dan panggang hingga matang aman. '
          'Panggang tomat serta paprika secara terpisah. '
          'Sajikan bersama sayuran panggang.',
    ),

    // AUSTRIA
    Meal(
      id: 'local_austria_001',
      name: 'Wiener Schnitzel',
      image: '',
      category: 'Beef',
      area: 'Austrian',
      ingredients: [
        '300 g daging sapi muda',
        '100 g tepung terigu',
        '2 butir telur',
        '150 g tepung roti',
        'Minyak untuk menggoreng',
        '1 buah lemon',
        'Garam dan lada secukupnya',
      ],
      instructions: 'Pipihkan irisan daging. '
          'Bumbui dengan garam dan lada. '
          'Balurkan daging pada tepung terigu, '
          'telur kocok dan tepung roti. '
          'Goreng hingga berwarna keemasan '
          'dan daging matang aman. '
          'Tiriskan dan sajikan bersama lemon.',
    ),

    // BANGLADESH
    Meal(
      id: 'local_bangladesh_001',
      name: 'Khichuri',
      image: '',
      category: 'Vegetarian',
      area: 'Bangladeshi',
      ingredients: [
        '200 g beras',
        '100 g kacang hijau belah',
        '1 buah bawang bombai',
        '1 sdt kunyit',
        '1 sdt jintan',
        '2 sdm minyak',
        '700 ml air',
        'Garam secukupnya',
      ],
      instructions: 'Cuci beras dan kacang hingga bersih. '
          'Sangrai kacang sebentar. '
          'Tumis bawang dan rempah. '
          'Masukkan beras serta kacang. '
          'Tambahkan air dan garam. '
          'Masak dengan api kecil hingga seluruh '
          'bahan lunak dan air terserap.',
    ),

    // BHUTAN
    Meal(
      id: 'local_bhutan_001',
      name: 'Ema Datshi',
      image: '',
      category: 'Vegetarian',
      area: 'Bhutanese',
      ingredients: [
        '150 g cabai hijau besar',
        '150 g keju',
        '1 buah bawang bombai',
        '2 siung bawang putih',
        '1 buah tomat',
        '150 ml air',
        '1 sdm mentega',
        'Garam secukupnya',
      ],
      instructions: 'Potong cabai, bawang dan tomat. '
          'Masukkan sayuran bersama air ke dalam panci. '
          'Masak hingga sayuran melunak. '
          'Tambahkan mentega dan keju. '
          'Aduk dengan api kecil hingga keju meleleh. '
          'Sajikan bersama nasi.',
    ),

    // BRAZIL
    Meal(
      id: 'local_brazil_001',
      name: 'Brigadeiro',
      image: '',
      category: 'Dessert',
      area: 'Brazilian',
      ingredients: [
        '397 g susu kental manis',
        '3 sdm bubuk kakao',
        '1 sdm mentega',
        '100 g meses cokelat',
      ],
      instructions: 'Campurkan susu kental manis, kakao '
          'dan mentega dalam panci. '
          'Masak dengan api kecil sambil diaduk '
          'hingga campuran mengental. '
          'Dinginkan. Bentuk menjadi bola kecil '
          'kemudian balurkan pada meses cokelat.',
    ),

    // CAMBODIA
    Meal(
      id: 'local_cambodia_001',
      name: 'Fish Amok',
      image: '',
      category: 'Seafood',
      area: 'Cambodian',
      ingredients: [
        '300 g fillet ikan',
        '250 ml santan',
        '1 butir telur',
        '2 batang serai',
        '2 siung bawang putih',
        '1 sdt kunyit',
        '1 sdm kecap ikan',
        'Daun pisang secukupnya',
      ],
      instructions: 'Haluskan serai, bawang putih dan kunyit. '
          'Campurkan dengan santan serta kecap ikan. '
          'Masukkan ikan dan telur kocok. '
          'Tempatkan campuran dalam wadah tahan panas '
          'yang dilapisi daun pisang. '
          'Kukus hingga telur mengeras dan ikan matang '
          'dengan suhu internal minimal 63 derajat Celsius.',
    ),

    // COLOMBIA
    Meal(
      id: 'local_colombia_001',
      name: 'Arepas Colombianas',
      image: '',
      category: 'Breakfast',
      area: 'Colombian',
      ingredients: [
        '250 g tepung jagung precooked',
        '300 ml air hangat',
        '100 g keju',
        '1 sdm mentega',
        '1 sdt garam',
      ],
      instructions: 'Campurkan tepung jagung, air dan garam. '
          'Diamkan adonan beberapa menit. '
          'Tambahkan keju parut. '
          'Bentuk adonan menjadi bulatan pipih. '
          'Panggang di wajan dengan sedikit mentega '
          'hingga kedua sisi berwarna keemasan.',
    ),

    // CUBA
    Meal(
      id: 'local_cuba_001',
      name: 'Ropa Vieja',
      image: '',
      category: 'Beef',
      area: 'Cuban',
      ingredients: [
        '400 g daging sapi',
        '1 buah bawang bombai',
        '1 buah paprika',
        '3 buah tomat',
        '3 siung bawang putih',
        '1 sdt jintan',
        '2 sdm minyak',
        '400 ml kaldu',
      ],
      instructions: 'Rebus daging hingga empuk lalu suwir. '
          'Tumis bawang putih, bawang bombai dan paprika. '
          'Tambahkan tomat, jintan dan kaldu. '
          'Masukkan daging suwir. '
          'Masak hingga kuah mengental. '
          'Sajikan bersama nasi.',
    ),

    // ETHIOPIA
    Meal(
      id: 'local_ethiopia_001',
      name: 'Misir Wat',
      image: '',
      category: 'Vegetarian',
      area: 'Ethiopian',
      ingredients: [
        '200 g lentil merah',
        '1 buah bawang bombai',
        '3 siung bawang putih',
        '2 sdm bumbu berbere',
        '2 sdm minyak',
        '500 ml air',
        'Garam secukupnya',
      ],
      instructions: 'Cuci lentil hingga bersih. '
          'Tumis bawang bombai dan bawang putih. '
          'Masukkan bumbu berbere. '
          'Tambahkan lentil dan air. '
          'Masak hingga lentil lunak dan kuah mengental. '
          'Tambahkan garam lalu sajikan.',
    ),

    // FINLANDIA
    Meal(
      id: 'local_finland_001',
      name: 'Lohikeitto',
      image: '',
      category: 'Seafood',
      area: 'Finnish',
      ingredients: [
        '300 g salmon',
        '3 buah kentang',
        '1 buah wortel',
        '1 batang daun bawang',
        '200 ml krim',
        '500 ml kaldu ikan',
        'Daun dill secukupnya',
        'Garam dan lada secukupnya',
      ],
      instructions: 'Potong kentang, wortel dan salmon. '
          'Didihkan kaldu bersama sayuran. '
          'Masak hingga kentang empuk. '
          'Tambahkan salmon dan krim. '
          'Masak perlahan hingga salmon matang '
          'dengan suhu internal minimal 63 derajat Celsius. '
          'Tambahkan dill, garam dan lada.',
    ),

    // GEORGIA
    Meal(
      id: 'local_georgia_001',
      name: 'Khachapuri',
      image: '',
      category: 'Breakfast',
      area: 'Georgian',
      ingredients: [
        '300 g tepung terigu',
        '180 ml air hangat',
        '1 sdt ragi',
        '200 g keju',
        '1 butir telur',
        '1 sdm mentega',
        '1 sdt garam',
      ],
      instructions: 'Campurkan tepung, air, ragi dan garam. '
          'Uleni lalu diamkan hingga mengembang. '
          'Bentuk adonan seperti perahu. '
          'Isi bagian tengah dengan keju. '
          'Panggang pada suhu 200 derajat Celsius '
          'hingga roti matang. Tambahkan telur '
          'dan lanjutkan memanggang hingga telur matang.',
    ),

    // GHANA
    Meal(
      id: 'local_ghana_001',
      name: 'Red Red',
      image: '',
      category: 'Vegetarian',
      area: 'Ghanaian',
      ingredients: [
        '250 g kacang tunggak matang',
        '3 buah tomat',
        '1 buah bawang bombai',
        '2 siung bawang putih',
        '3 sdm minyak sawit merah',
        '2 buah pisang plantain',
        'Garam secukupnya',
      ],
      instructions: 'Tumis bawang dan tomat menggunakan minyak sawit. '
          'Tambahkan kacang tunggak matang. '
          'Masak hingga saus mengental. '
          'Iris pisang plantain kemudian goreng '
          'hingga berwarna keemasan. '
          'Sajikan kacang bersama pisang goreng.',
    ),

    // HUNGARIA
    Meal(
      id: 'local_hungary_001',
      name: 'Hungarian Goulash',
      image: '',
      category: 'Beef',
      area: 'Hungarian',
      ingredients: [
        '400 g daging sapi',
        '2 buah kentang',
        '1 buah wortel',
        '1 buah bawang bombai',
        '2 sdm paprika bubuk',
        '2 sdm minyak',
        '600 ml kaldu',
        'Garam secukupnya',
      ],
      instructions: 'Tumis bawang bombai hingga harum. '
          'Tambahkan paprika bubuk dan daging. '
          'Tuangkan kaldu kemudian masak perlahan '
          'hingga daging empuk. '
          'Tambahkan kentang dan wortel. '
          'Masak kembali hingga seluruh bahan matang.',
    ),

    // NEPAL
    Meal(
      id: 'local_nepal_001',
      name: 'Dal Bhat',
      image: '',
      category: 'Vegetarian',
      area: 'Nepalese',
      ingredients: [
        '200 g beras',
        '150 g lentil',
        '1 buah bawang bombai',
        '2 siung bawang putih',
        '1 sdt kunyit',
        '1 sdt jintan',
        '2 sdm minyak',
        'Garam secukupnya',
      ],
      instructions: 'Masak beras hingga menjadi nasi. '
          'Rebus lentil hingga lunak. '
          'Tumis bawang, kunyit dan jintan. '
          'Campurkan bumbu ke dalam lentil. '
          'Tambahkan garam dan masak hingga mengental. '
          'Sajikan lentil bersama nasi.',
    ),

    // PERU
    Meal(
      id: 'local_peru_001',
      name: 'Lomo Saltado',
      image: '',
      category: 'Beef',
      area: 'Peruvian',
      ingredients: [
        '300 g daging sapi',
        '1 buah bawang bombai',
        '2 buah tomat',
        '2 buah kentang',
        '2 sdm kecap asin',
        '1 sdm cuka',
        '2 sdm minyak',
        '200 g nasi matang',
      ],
      instructions: 'Potong kentang lalu goreng hingga matang. '
          'Iris daging sapi dan tumis dengan api besar '
          'hingga matang aman. '
          'Tambahkan bawang bombai dan tomat. '
          'Masukkan kecap asin serta cuka. '
          'Aduk sebentar dan sajikan '
          'bersama kentang goreng serta nasi.',
    ),

    // SWISS
    Meal(
      id: 'local_switzerland_001',
      name: 'Swiss Rosti',
      image: '',
      category: 'Breakfast',
      area: 'Swiss',
      ingredients: [
        '500 g kentang',
        '2 sdm mentega',
        '1 sdm minyak',
        'Garam secukupnya',
        'Lada secukupnya',
      ],
      instructions: 'Kupas dan parut kentang. '
          'Peras kelebihan air. '
          'Tambahkan garam dan lada. '
          'Panaskan minyak serta mentega. '
          'Pipihkan kentang dalam wajan. '
          'Masak dengan api sedang hingga bagian tengah '
          'matang dan kedua sisi keemasan.',
    ),

    // VENEZUELA
    Meal(
      id: 'local_venezuela_001',
      name: 'Arepa Reina Pepiada',
      image: '',
      category: 'Chicken',
      area: 'Venezuelan',
      ingredients: [
        '250 g tepung jagung precooked',
        '300 ml air',
        '200 g ayam matang suwir',
        '1 buah alpukat',
        '2 sdm mayones',
        '1 sdm air jeruk nipis',
        'Garam secukupnya',
      ],
      instructions: 'Campurkan tepung jagung dengan air dan garam. '
          'Bentuk adonan bulat pipih. '
          'Panggang dalam wajan hingga matang. '
          'Haluskan alpukat dan campurkan dengan '
          'ayam matang, mayones dan jeruk nipis. '
          'Belah arepa lalu masukkan isian ayam.',
    ),
  ];

  static bool matchesArea(
    String recipeArea,
    String selectedArea,
  ) {
    final valid = aliases(selectedArea).map(normalize).toSet();

    return valid.contains(
      normalize(recipeArea),
    );
  }

  static List<Meal> byArea(String area) {
    return recipes.where((meal) {
      return matchesArea(meal.area, area);
    }).toList();
  }

  static Meal? byId(String id) {
    for (final meal in recipes) {
      if (meal.id == id) {
        return meal;
      }
    }

    return null;
  }

  static List<Meal> search(String query) {
    final keyword = normalize(query);

    if (keyword.isEmpty) return [];

    return recipes.where((meal) {
      return normalize(meal.name).contains(keyword);
    }).toList();
  }

  static List<Meal> byCategory(String category) {
    return recipes.where((meal) {
      return normalize(meal.category) == normalize(category);
    }).toList();
  }
}
