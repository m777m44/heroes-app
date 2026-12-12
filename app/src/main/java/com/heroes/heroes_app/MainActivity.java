package com.heroes.asiafinder;

import android.Manifest;
import android.app.Activity;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.net.Uri;
import android.os.Bundle;
import android.provider.ContactsContract;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.TextView;
import android.widget.Toast;
import java.util.Locale;

public class MainActivity extends Activity {

    private static final int REQUEST_CONTACTS = 1001;

    private EditText searchInput;
    private TextView statusText;
    private TextView resultNameText;
    private TextView resultPhoneText;
    private Button callButton;
    private Button copyButton;
    private String lastFoundPhone;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        searchInput = (EditText) findViewById(R.id.searchInput);
        Button searchButton = (Button) findViewById(R.id.searchButton);
        statusText = (TextView) findViewById(R.id.statusText);
        resultNameText = (TextView) findViewById(R.id.resultNameText);
        resultPhoneText = (TextView) findViewById(R.id.resultPhoneText);
        callButton = (Button) findViewById(R.id.callButton);
        copyButton = (Button) findViewById(R.id.copyButton);

        searchButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (hasContactsPermission()) {
                    searchContacts();
                } else {
                    requestContactsPermission();
                }
            }
        });

        callButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (lastFoundPhone != null && !lastFoundPhone.trim().isEmpty()) {
                    String cleanPhone = lastFoundPhone.replace(" ", "").replace("-", "");
                    Intent intent = new Intent(Intent.ACTION_DIAL, Uri.parse("tel:" + cleanPhone));
                    startActivity(intent);
                }
            }
        });

        copyButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (lastFoundPhone != null && !lastFoundPhone.trim().isEmpty()) {
                    ClipboardManager clipboard = (ClipboardManager) getSystemService(Context.CLIPBOARD_SERVICE);
                    ClipData clip = ClipData.newPlainText("phone", lastFoundPhone);
                    clipboard.setPrimaryClip(clip);
                    Toast.makeText(MainActivity.this, "تم نسخ الرقم", Toast.LENGTH_SHORT).show();
                }
            }
        });

        if (hasContactsPermission()) {
            searchContacts();
        } else {
            statusText.setText("امنح إذن جهات الاتصال لكي يبحث التطبيق تلقائيًا عن اسيا.");
            requestContactsPermission();
        }
    }

    private boolean hasContactsPermission() {
        return checkSelfPermission(Manifest.permission.READ_CONTACTS) == PackageManager.PERMISSION_GRANTED;
    }

    private void requestContactsPermission() {
        requestPermissions(new String[]{Manifest.permission.READ_CONTACTS}, REQUEST_CONTACTS);
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == REQUEST_CONTACTS) {
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                searchContacts();
            } else {
                statusText.setText("تم رفض إذن جهات الاتصال. يمكنك منحه ثم الضغط على بحث الآن.");
                Toast.makeText(this, "يجب منح إذن جهات الاتصال للبحث", Toast.LENGTH_LONG).show();
            }
        }
    }

    private void searchContacts() {
        String queryRaw = searchInput.getText().toString().trim();
        if (queryRaw.isEmpty()) {
            queryRaw = "اسيا";
            searchInput.setText(queryRaw);
        }

        String queryNorm = normalize(queryRaw);
        String[] queryTokens = queryNorm.split(" ");

        String bestName = null;
        String bestPhone = null;
        int bestScore = -1;
        Cursor cursor = null;

        try {
            cursor = getContentResolver().query(
                    ContactsContract.CommonDataKinds.Phone.CONTENT_URI,
                    new String[]{
                            ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
                            ContactsContract.CommonDataKinds.Phone.NUMBER
                    },
                    null,
                    null,
                    ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME + " ASC"
            );

            if (cursor != null && cursor.moveToFirst()) {
                int nameIndex = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME);
                int numberIndex = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.NUMBER);

                if (nameIndex >= 0 && numberIndex >= 0) {
                    do {
                        String name = cursor.getString(nameIndex);
                        String phone = cursor.getString(numberIndex);

                        if (name == null || phone == null || phone.trim().isEmpty()) {
                            continue;
                        }

                        String nameNorm = normalize(name);
                        int score = 0;

                        for (String token : queryTokens) {
                            if (!token.isEmpty() && nameNorm.contains(token)) {
                                score++;
                            }
                        }

                        if (nameNorm.equals(queryNorm)) {
                            score += 10;
                        }

                        if (queryNorm.contains("اسيا") && nameNorm.contains("اسيا")) {
                            score += 2;
                        }

                        if (score > bestScore) {
                            bestScore = score;
                            bestName = name;
                            bestPhone = phone.trim();
                        }
                    } while (cursor.moveToNext());
                }
            }
        } catch (Exception e) {
            statusText.setText("حدث خطأ أثناء البحث في جهات الاتصال.");
            return;
        } finally {
            if (cursor != null) {
                cursor.close();
            }
        }

        if (bestName != null && bestPhone != null && bestScore > 0) {
            lastFoundPhone = bestPhone;
            statusText.setText("تم العثور على الشخص المطلوب:");
            resultNameText.setText("الاسم: " + bestName);
            resultPhoneText.setText("الرقم: " + bestPhone);
            callButton.setEnabled(true);
            copyButton.setEnabled(true);
        } else {
            lastFoundPhone = null;
            statusText.setText("لم يتم العثور على '" + queryRaw + "'. جرّب: آسيا، Asia، أو رقمي اسيا ثم اضغط بحث الآن.");
            resultNameText.setText("الاسم: -");
            resultPhoneText.setText("الرقم: -");
            callButton.setEnabled(false);
            copyButton.setEnabled(false);
        }
    }

    private String normalize(String input) {
        if (input == null) {
            return "";
        }
        String s = input.trim().toLowerCase(Locale.ROOT);
        s = s.replace("أ", "ا")
                .replace("إ", "ا")
                .replace("آ", "ا")
                .replace("ٱ", "ا")
                .replace("ة", "ه")
                .replace("ى", "ي")
                .replace("ئ", "ي")
                .replace("ؤ", "و")
                .replace("ـ", "");
        s = s.replaceAll("[\\u064B-\\u0652]", "");
        s = s.replaceAll("[^\\u0621-\\u064A a-z0-9]", " ");
        s = s.replaceAll("\\s+", " ").trim();
        return s;
    }
}