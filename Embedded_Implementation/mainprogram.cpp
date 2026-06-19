#include <iostream>
#include <vector>
#include <cmath>
#include <random>
#include <fstream>
#include <sstream>
#include <string>

using namespace std;
 

int main(){

vector<double> t;
double fs=1000;
for(int i=0;i<1000;i++){        //equivalent to MATLAB t=0:1/fs:1
    t.push_back(i/fs);
}


vector<double> signal1;
vector<double> signal2;
for(double time:t){
    signal1.push_back(
        5*sin(2*M_PI*10*time)           //Equivalent to MATLAB 
     ) ;                                 // y=5*sin(2*pi*10*t)
        signal2.push_back(                 //   y=9*sin(2*pi*30*t) 
        9*sin(2*M_PI*30*time)
    );
 }

  
 vector<double> combined;
 for(int i=0;i<t.size();i++){           //Equivalent to 
    combined.push_back(                 //signal=y+z;
        signal1[i]+signal2[i]
    );
 }



 random_device rd;
 mt19937 gen(rd());
   
 normal_distribution<double>         //generation of noise
 noise(0.0,0.1);

 vector<double> noisy;


 for(int i=0;i<combined.size();i++){              // Addition Of Noise to 
       noisy.push_back(                           //the main signal
           combined[i]+noise(gen));                   

 }



 vector<double> h;
 ifstream  file("fir_coefficients.csv");
 string line;
 if(getline(file,line))
      { 
        stringstream ss(line);
        string value;
        while (getline(ss,value,','))
        { 
            h.push_back(stod(value));
        }
      }



      cout << "Total Coefficients = "
           << h.size()
           << endl;


    double sum =0;
    for (double coeff:h){
        sum+=coeff;
    }
    
    cout<<"coefficients sum ="<<sum<< endl;


for(double coeff:h){

     cout<< coeff <<endl;

         }
        
 vector<double>filtered(
    noisy.size(),0
 ) ;                    


for(int i=0;i<noisy.size();i++){
    for(int j=0;j<h.size();j++){
        if(i-j>=0){

            filtered[i]+=h[j]*noisy[i-j];
        }
    }
}



cout<<"Original\tNoisy\tFiltered\n";
for(int i=0;i<50;i++){
    cout
    <<combined[i]
    <<"\t"
    <<noisy[i]
    <<"\t"
    <<filtered[i]
    <<endl;
}

ofstream output("results.csv");
 output<<"Original,Noisy,Filtered\n";

 for(int i=0;i<combined.size();i++){
    output
    <<combined[i]<<","
    <<noisy[i]<<","
    <<filtered[i]
    <<"\n";
 }
}