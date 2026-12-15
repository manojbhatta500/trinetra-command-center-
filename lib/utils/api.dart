// baseUrl MUST end with '/': every endpoint below is '${baseUrl}path'.
String baseUrl = 'http://127.0.0.1:8000/';
//local ip = http://127.0.0.1:8000/
// String baseUrl = 'http://56.228.15.46/';

String login = '${baseUrl}user/login';

String signup = '${baseUrl}user/signup';

String  get_my_cred = '${baseUrl}user/me'; // includes token 


String allUsers = '${baseUrl}all-users/'; // GET, needs Bearer token

String userTypes = '${baseUrl}user-types/'; // GET, public

String createInvite = '${baseUrl}invite/'; // POST {email, user_type_id}, needs Bearer token


String inviteCart = '${baseUrl}invite-cart/'; // GET, needs Superadmin Bearer token


// Onboarding: public, and NO slash at the end.
String inviteVerify = '${baseUrl}invite/verify'; // POST {email, code}

String inviteAccept = '${baseUrl}invite/accept'; // POST {email, code, password}
