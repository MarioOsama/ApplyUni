import 'package:flutter/widgets.dart';

/// Lucide 0.469 icons, drawn from the bundled `Lucide` icon font.
///
/// The codepoints come from `lucide.css` in `lucide-static@0.469.0`
/// (data-model §6, research R3). Every constant is `const` on purpose:
/// release builds tree-shake the icon font only through `const IconData`,
/// so building one from a codepoint at runtime would fail the build.
///
/// Later specs add codepoints from the same `lucide.css`, with no new
/// asset.
abstract final class AppIcons {
  static const String _family = 'Lucide';

  /// Lucide `compass` (U+E09F).
  static const IconData compass = IconData(0xe09f, fontFamily: _family);

  /// Lucide `heart` (U+E0F5).
  static const IconData heart = IconData(0xe0f5, fontFamily: _family);

  /// Lucide `file-text` (U+E0D0).
  static const IconData fileText = IconData(0xe0d0, fontFamily: _family);

  /// Lucide `circle-user` (U+E465).
  static const IconData circleUser = IconData(0xe465, fontFamily: _family);

  /// Lucide `bell` (U+E05D).
  static const IconData bell = IconData(0xe05d, fontFamily: _family);

  /// Lucide `search` (U+E154).
  static const IconData search = IconData(0xe154, fontFamily: _family);

  /// Lucide `chevron-left` (U+E072).
  ///
  /// Directional: [Icon] mirrors it in right-to-left layouts (R3).
  static const IconData chevronLeft = IconData(
    0xe072,
    fontFamily: _family,
    matchTextDirection: true,
  );

  /// Lucide `chevron-right` (U+E073).
  ///
  /// Directional: [Icon] mirrors it in right-to-left layouts (R3).
  static const IconData chevronRight = IconData(
    0xe073,
    fontFamily: _family,
    matchTextDirection: true,
  );

  /// Lucide `chevron-down` (U+E071).
  static const IconData chevronDown = IconData(0xe071, fontFamily: _family);

  /// Lucide `x` (U+E1B1).
  static const IconData x = IconData(0xe1b1, fontFamily: _family);

  /// Lucide `check` (U+E070).
  static const IconData check = IconData(0xe070, fontFamily: _family);

  /// Lucide `plus` (U+E140).
  static const IconData plus = IconData(0xe140, fontFamily: _family);

  /// Lucide `share` (U+E158).
  static const IconData share = IconData(0xe158, fontFamily: _family);

  /// Lucide `landmark` (U+E239).
  static const IconData landmark = IconData(0xe239, fontFamily: _family);

  /// Lucide `building-2` (U+E28F).
  static const IconData building2 = IconData(0xe28f, fontFamily: _family);

  /// Lucide `palette` (U+E1DC).
  static const IconData palette = IconData(0xe1dc, fontFamily: _family);

  /// Lucide `briefcase` (U+E066).
  static const IconData briefcase = IconData(0xe066, fontFamily: _family);

  /// Lucide `cog` (U+E30A).
  static const IconData cog = IconData(0xe30a, fontFamily: _family);

  /// Lucide `cpu` (U+E0AD).
  static const IconData cpu = IconData(0xe0ad, fontFamily: _family);

  /// Lucide `stethoscope` (U+E2F0).
  static const IconData stethoscope = IconData(0xe2f0, fontFamily: _family);

  /// Lucide `graduation-cap` (U+E233).
  static const IconData graduationCap = IconData(0xe233, fontFamily: _family);

  // Spec 005 field icons (research R5).
  /// Lucide `scale` (U+E211).
  static const IconData scale = IconData(0xe211, fontFamily: _family);

  /// Lucide `flask-conical` (U+E0DA).
  static const IconData flaskConical = IconData(0xe0da, fontFamily: _family);

  /// Lucide `plane` (U+E1DD).
  static const IconData plane = IconData(0xe1dd, fontFamily: _family);

  /// Lucide `megaphone` (U+E234).
  static const IconData megaphone = IconData(0xe234, fontFamily: _family);

  /// Lucide `brain` (U+E3C9).
  static const IconData brain = IconData(0xe3c9, fontFamily: _family);

  /// Lucide `trophy` (U+E376).
  static const IconData trophy = IconData(0xe376, fontFamily: _family);

  /// Lucide `chart-line` (U+E2A4).
  static const IconData chartLine = IconData(0xe2a4, fontFamily: _family);

  /// Lucide `book-open` (U+E063).
  static const IconData bookOpen = IconData(0xe063, fontFamily: _family);

  /// Lucide `circle-x` (U+E088): the search field's clear button (spec 005).
  static const IconData circleX = IconData(0xe088, fontFamily: _family);

  /// Lucide `log-in` (U+E110): the account sheet's bubble (spec 005, G.3).
  static const IconData logIn = IconData(0xe110, fontFamily: _family);

  /// Lucide `clock` (U+E08B).
  static const IconData clock = IconData(0xe08b, fontFamily: _family);

  /// Lucide `calendar` (U+E067).
  static const IconData calendar = IconData(0xe067, fontFamily: _family);

  /// Lucide `badge-check` (U+E240).
  static const IconData badgeCheck = IconData(0xe240, fontFamily: _family);

  /// Lucide `message-circle` (U+E119).
  static const IconData messageCircle = IconData(0xe119, fontFamily: _family);

  /// Lucide `mail` (U+E112).
  static const IconData mail = IconData(0xe112, fontFamily: _family);

  /// Lucide `upload` (U+E19D).
  static const IconData upload = IconData(0xe19d, fontFamily: _family);

  /// Lucide `file-check` (U+E0C5).
  static const IconData fileCheck = IconData(0xe0c5, fontFamily: _family);

  /// Lucide `file-image` (U+E31C).
  static const IconData fileImage = IconData(0xe31c, fontFamily: _family);

  /// Lucide `folder` (U+E0DC).
  static const IconData folder = IconData(0xe0dc, fontFamily: _family);

  /// Lucide `send` (U+E155).
  static const IconData send = IconData(0xe155, fontFamily: _family);

  /// Lucide `list-checks` (U+E1CF).
  static const IconData listChecks = IconData(0xe1cf, fontFamily: _family);

  /// Lucide `circle` (U+E07A).
  static const IconData circle = IconData(0xe07a, fontFamily: _family);

  /// Lucide `circle-check` (U+E225).
  static const IconData circleCheck = IconData(0xe225, fontFamily: _family);

  /// Lucide `receipt` (U+E3D6).
  static const IconData receipt = IconData(0xe3d6, fontFamily: _family);

  /// Lucide `phone-missed` (U+E13A).
  static const IconData phoneMissed = IconData(0xe13a, fontFamily: _family);

  /// Lucide `ban` (U+E055).
  static const IconData ban = IconData(0xe055, fontFamily: _family);

  /// Lucide `circle-alert` (U+E07B).
  static const IconData circleAlert = IconData(0xe07b, fontFamily: _family);

  /// Lucide `info` (U+E0FE).
  static const IconData info = IconData(0xe0fe, fontFamily: _family);

  /// Lucide `wifi-off` (U+E1AE).
  static const IconData wifiOff = IconData(0xe1ae, fontFamily: _family);

  /// Lucide `cloud-off` (U+E091).
  static const IconData cloudOff = IconData(0xe091, fontFamily: _family);

  /// Lucide `refresh-cw` (U+E148).
  static const IconData refreshCw = IconData(0xe148, fontFamily: _family);

  /// Lucide `search-x` (U+E4B1).
  static const IconData searchX = IconData(0xe4b1, fontFamily: _family);

  /// Lucide `columns-3` (U+E09D).
  static const IconData columns3 = IconData(0xe09d, fontFamily: _family);

  /// Lucide `globe` (U+E0EB).
  static const IconData globe = IconData(0xe0eb, fontFamily: _family);

  /// Lucide `shield` (U+E15B).
  static const IconData shield = IconData(0xe15b, fontFamily: _family);

  /// Lucide `lock` (U+E10E).
  static const IconData lock = IconData(0xe10e, fontFamily: _family);

  /// Lucide `log-out` (U+E111).
  ///
  /// Directional: [Icon] mirrors it in right-to-left layouts, so the arrow
  /// leaves through the end edge (spec 003, A.11 and A.12).
  static const IconData logOut = IconData(
    0xe111,
    fontFamily: _family,
    matchTextDirection: true,
  );

  /// Lucide `eye` (U+E0BE): show a hidden password (spec 003, A.3, A.5).
  static const IconData eye = IconData(0xe0be, fontFamily: _family);

  /// Lucide `eye-off` (U+E0BF): hide a shown password (spec 003).
  static const IconData eyeOff = IconData(0xe0bf, fontFamily: _family);

  /// Lucide `map-pin` (U+E114): Welcome's location chip (spec 003, A.1).
  static const IconData mapPin = IconData(0xe114, fontFamily: _family);

  /// Lucide `key-round` (U+E4A7): Password updated (spec 004, A.9).
  static const IconData keyRound = IconData(0xe4a7, fontFamily: _family);

  /// Lucide `badge-percent` (U+E47E): P.1's scholarship line (spec 005,
  /// Maro 2026-11-09).
  static const IconData badgePercent = IconData(0xe47e, fontFamily: _family);

  /// Lucide `repeat` (U+E149): "Switch programme?" (spec 006, AP.2).
  static const IconData repeat = IconData(0xe149, fontFamily: _family);

  /// Lucide `cloud` (U+E08C): Saved's account note (spec 006, F.1).
  static const IconData cloud = IconData(0xe08c, fontFamily: _family);

  /// Lucide `trash-2` (U+E18D): the delete button of a document row (spec
  /// 007, D.1).
  static const IconData trash2 = IconData(0xe18d, fontFamily: _family);

  /// Lucide `file` (U+E0C4): a stored file of a kind the app can't name
  /// (spec 007, the file row).
  static const IconData file = IconData(0xe0c4, fontFamily: _family);

  /// Lucide `image` (U+E0F9): an image file in a document row (spec 007,
  /// D.1).
  static const IconData image = IconData(0xe0f9, fontFamily: _family);

  /// Lucide `file-search` (U+E0CF): an application that can't be found
  /// (spec 007, MA.7).
  static const IconData fileSearch = IconData(0xe0cf, fontFamily: _family);

  /// Lucide `id-card` (U+E61B): the Passport choice and its replace sheet
  /// (spec 007, D.2, D.9).
  static const IconData idCard = IconData(0xe61b, fontFamily: _family);

  /// Lucide `paperclip` (U+E130): the Attachment choice (spec 007, D.2).
  static const IconData paperclip = IconData(0xe130, fontFamily: _family);

  /// Lucide `camera` (U+E068): "Take a photo" (spec 007, D.3).
  static const IconData camera = IconData(0xe068, fontFamily: _family);

  /// Lucide `camera-off` (U+E069): the camera access sheet (spec 007, D.7).
  static const IconData cameraOff = IconData(0xe069, fontFamily: _family);

  /// Lucide `image-off` (U+E1BF): the photos access sheet (spec 007, D.7,
  /// photos variant; the frame draws the camera one only).
  static const IconData imageOff = IconData(0xe1bf, fontFamily: _family);

  /// Lucide `bell-off` (U+E05E): N.7's banner while notifications are off
  /// (spec 008).
  static const IconData bellOff = IconData(0xe05e, fontFamily: _family);

  /// Lucide `bell-ring` (U+E223): N.6's bubble (spec 008).
  static const IconData bellRing = IconData(0xe223, fontFamily: _family);

  /// Lucide `file-up` (U+E32A): N.6's "Documents you need to send" line
  /// (spec 008).
  static const IconData fileUp = IconData(0xe32a, fontFamily: _family);

  /// Lucide `link-2` (U+E108): between the two logos of Link account (spec
  /// 009, A.19).
  static const IconData link2 = IconData(0xe108, fontFamily: _family);

  /// Lucide `folder-open` (U+E246): My documents on the Profile tab (spec
  /// 009, PR.1).
  static const IconData folderOpen = IconData(0xe246, fontFamily: _family);

  /// Lucide `message-square-text` (U+E579): Contact us (spec 009, PR.1,
  /// PR.3).
  static const IconData messageSquareText = IconData(
    0xe579,
    fontFamily: _family,
  );

  /// Lucide `phone` (U+E136): Call us (spec 009, PR.1).
  static const IconData phone = IconData(0xe136, fontFamily: _family);

  /// Lucide `external-link` (U+E0BD): a row that leaves the app (spec 009,
  /// PR.1).
  static const IconData externalLink = IconData(0xe0bd, fontFamily: _family);

  /// Lucide `shield-check` (U+E1FE): Privacy policy (spec 009, PR.1).
  static const IconData shieldCheck = IconData(0xe1fe, fontFamily: _family);

  /// Lucide `scroll-text` (U+E463): Terms of use (spec 009, PR.1).
  static const IconData scrollText = IconData(0xe463, fontFamily: _family);

  /// Lucide `star` (U+E179): Rate ApplyUni (spec 009, PR.1).
  static const IconData star = IconData(0xe179, fontFamily: _family);

  /// Lucide `user-x` (U+E1A2): "Your profile and contact details" in AD.1
  /// (spec 009).
  static const IconData userX = IconData(0xe1a2, fontFamily: _family);

  /// Lucide `user-check` (U+E19F): "We filled in your name and phone from
  /// your profile" on Contact us (spec 009, CT.1).
  static const IconData userCheck = IconData(0xe19f, fontFamily: _family);

  /// Every icon above, in data-model §6 order, for the gallery's icon grid.
  ///
  /// A `const` list, so the gallery never builds an [IconData] at runtime.
  static const List<IconData> all = [
    compass,
    heart,
    fileText,
    circleUser,
    bell,
    search,
    chevronLeft,
    chevronRight,
    chevronDown,
    x,
    check,
    plus,
    share,
    landmark,
    building2,
    palette,
    briefcase,
    cog,
    cpu,
    stethoscope,
    graduationCap,
    scale,
    flaskConical,
    plane,
    megaphone,
    brain,
    trophy,
    chartLine,
    bookOpen,
    circleX,
    logIn,
    clock,
    calendar,
    badgeCheck,
    messageCircle,
    mail,
    upload,
    fileCheck,
    fileImage,
    folder,
    send,
    listChecks,
    circle,
    circleCheck,
    receipt,
    phoneMissed,
    ban,
    circleAlert,
    info,
    wifiOff,
    cloudOff,
    refreshCw,
    searchX,
    columns3,
    globe,
    shield,
    lock,
    logOut,
    eye,
    eyeOff,
    mapPin,
    keyRound,
    badgePercent,
    repeat,
    cloud,
    trash2,
    file,
    image,
    fileSearch,
    idCard,
    paperclip,
    camera,
    cameraOff,
    imageOff,
    bellOff,
    bellRing,
    fileUp,
    link2,
    folderOpen,
    messageSquareText,
    phone,
    externalLink,
    shieldCheck,
    scrollText,
    star,
    userX,
    userCheck,
  ];

  /// The Lucide name of each entry in [all], at the same index.
  static const List<String> names = [
    'compass',
    'heart',
    'file-text',
    'circle-user',
    'bell',
    'search',
    'chevron-left',
    'chevron-right',
    'chevron-down',
    'x',
    'check',
    'plus',
    'share',
    'landmark',
    'building-2',
    'palette',
    'briefcase',
    'cog',
    'cpu',
    'stethoscope',
    'graduation-cap',
    'scale',
    'flask-conical',
    'plane',
    'megaphone',
    'brain',
    'trophy',
    'chart-line',
    'book-open',
    'circle-x',
    'log-in',
    'clock',
    'calendar',
    'badge-check',
    'message-circle',
    'mail',
    'upload',
    'file-check',
    'file-image',
    'folder',
    'send',
    'list-checks',
    'circle',
    'circle-check',
    'receipt',
    'phone-missed',
    'ban',
    'circle-alert',
    'info',
    'wifi-off',
    'cloud-off',
    'refresh-cw',
    'search-x',
    'columns-3',
    'globe',
    'shield',
    'lock',
    'log-out',
    'eye',
    'eye-off',
    'map-pin',
    'key-round',
    'badge-percent',
    'repeat',
    'cloud',
    'trash-2',
    'file',
    'image',
    'file-search',
    'id-card',
    'paperclip',
    'camera',
    'camera-off',
    'image-off',
    'bell-off',
    'bell-ring',
    'file-up',
    'link-2',
    'folder-open',
    'message-square-text',
    'phone',
    'external-link',
    'shield-check',
    'scroll-text',
    'star',
    'user-x',
    'user-check',
  ];
}
